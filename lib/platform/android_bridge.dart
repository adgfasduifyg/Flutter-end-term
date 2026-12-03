import 'dart:async';

import 'package:flutter/services.dart';

/// Dart side of the MethodChannel "haha/platform" (Kotlin side:
/// `HahaPlatformChannel.kt`). Method names and arguments follow the table in
/// docs/ARCHITECTURE.md.
///
/// Every call returns a safe default (false, null, nothing) when the channel
/// is missing (tests, non-Android runs) or Android reports an error, so
/// callers never have to catch.
class AndroidBridge {
  AndroidBridge({MethodChannel? channel}) : _channel = channel ?? const MethodChannel(channelName) {
    _tapController = StreamController<String>.broadcast();
    try {
      _channel.setMethodCallHandler(_handleCall);
    } catch (_) {
      // No Flutter binding (plain Dart test): taps are simply never received.
    }
  }

  static const String channelName = 'haha/platform';

  /// A tapped peer must be a 64-char lowercase hex public key: MainActivity
  /// is exported, so anything else did not come from our notifications.
  static final RegExp _peerPattern = RegExp(r'^[0-9a-f]{64}$');

  final MethodChannel _channel;
  late final StreamController<String> _tapController;

  /// Last tap given to a listener, so [takeLaunchPeer] does not return the
  /// same tap again if Kotlin still had it.
  String? _deliveredTap;

  /// Peer public keys of message notifications tapped while the app runs.
  /// A tap that comes while nobody listens (app still starting) stays on the
  /// Kotlin side and is read with [takeLaunchPeer].
  Stream<String> get notificationTaps => _tapController.stream;

  // Background service

  /// Starts the foreground service (and remembers it for after a reboot).
  Future<void> startKeepAlive() => _call<void>('startKeepAlive');

  Future<void> stopKeepAlive() => _call<void>('stopKeepAlive');

  Future<bool> isKeepAliveRunning() => _bool('isKeepAliveRunning');

  /// 26/11/2026: FLAG_SECURE on or off (kept by Android for the next start).
  Future<void> setSecureScreen(bool on) => _call<void>('setSecureScreen', <String, bool>{'on': on});

  /// Module 7: keeps the CPU and Wi-Fi awake while a file goes directly to
  /// or from another phone (`TransferLocks.kt`).
  Future<void> setTransferActive(bool active) =>
      _call<void>('setTransferActive', <String, bool>{'active': active});

  // Battery optimization

  Future<bool> isIgnoringBatteryOptimizations() => _bool('isIgnoringBatteryOptimizations');

  /// Opens the system dialog. Returns before the user answers.
  Future<void> requestIgnoreBatteryOptimizations() =>
      _call<void>('requestIgnoreBatteryOptimizations');

  Future<void> openBatteryOptimizationSettings() => _call<void>('openBatteryOptimizationSettings');

  // Notifications

  Future<void> openAppNotificationSettings() => _call<void>('openAppNotificationSettings');

  Future<bool> areNotificationsEnabled() => _bool('areNotificationsEnabled');

  /// Shows or replaces the notification of the chat with [peer]. With
  /// [readLabel] / [replyLabel] (26/11/2026) it gets "Đã đọc" / "Trả lời".
  Future<void> showMessageNotification({
    required String peer,
    required String title,
    required String body,
    String? replyLabel,
    String? replyHint,
    String? readLabel,
  }) {
    return _call<void>('showMessageNotification', <String, String>{
      'peer': peer,
      'title': title,
      'body': body,
      'replyLabel': ?replyLabel,
      'replyHint': ?replyHint,
      'readLabel': ?readLabel,
    });
  }

  /// 26/11/2026: texts Android shows itself (channel names, background
  /// notification, lock screen text), in the language chosen in the app.
  Future<void> setNativeTexts(Map<String, String> texts) => _call<void>('setNativeTexts', texts);

  /// 26/11/2026: "Trả lời" / "Đã đọc" pressed on a notification while the
  /// app runs. Presses while nobody listened are read with
  /// [takeNotificationActions].
  Stream<NotificationActionEvent> get notificationActions => _actionController.stream;
  final StreamController<NotificationActionEvent> _actionController =
      StreamController<NotificationActionEvent>.broadcast();

  Future<List<NotificationActionEvent>> takeNotificationActions() async {
    final list = await _call<List<Object?>>('takeNotificationActions') ?? const <Object?>[];
    return <NotificationActionEvent>[
      for (final item in list) ?NotificationActionEvent.fromMap(item),
    ];
  }

  Future<void> cancelNotification(String peer) =>
      _call<void>('cancelNotification', <String, String>{'peer': peer});

  Future<void> cancelAllNotifications() => _call<void>('cancelAllNotifications');

  /// Peer of the notification that opened the app, if any. Cleared after read.
  Future<String?> takeLaunchPeer() async {
    final peer = await _call<String>('takeLaunchPeer');
    final delivered = _deliveredTap;
    _deliveredTap = null;
    if (peer == null || !_peerPattern.hasMatch(peer)) return null;
    // The same tap may have reached a listener while this call was on its
    // way: hand it out only once.
    return peer == delivered ? null : peer;
  }

  // Network

  /// The active network has validated Internet access (Android's own check).
  Future<bool> isNetworkAvailable() => _bool('isNetworkAvailable');

  // Module 9: name and icon on the home screen (AppIcons.kt)

  /// The launcher entry enabled now ("LaunchHaha", "LaunchNotepad"...), null
  /// when unknown.
  Future<String?> getAppIcon() => _call<String>('getAppIcon');

  /// Enables [entry] and disables the other entries. False when Android
  /// refused.
  Future<bool> setAppIcon(String entry) async {
    try {
      await _channel.invokeMethod<void>('setAppIcon', <String, String>{'entry': entry});
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  // Calls from Kotlin

  Future<Object?> _handleCall(MethodCall call) async {
    switch (call.method) {
      case 'onNotificationTap':
        // true tells Kotlin the tap was handled; otherwise it keeps it for
        // takeLaunchPeer.
        final args = call.arguments;
        final peer = args is Map ? args['peer'] : null;
        if (peer is! String || !_peerPattern.hasMatch(peer) || !_tapController.hasListener) {
          return false;
        }
        _deliveredTap = peer;
        _tapController.add(peer);
        return true;
      case 'onNotificationAction':
        final event = NotificationActionEvent.fromMap(call.arguments);
        if (event == null || !_actionController.hasListener) return false;
        _actionController.add(event);
        return true;
      default:
        throw MissingPluginException('AndroidBridge: unknown method ${call.method}');
    }
  }

  Future<bool> _bool(String method) async => await _call<bool>(method) ?? false;

  Future<T?> _call<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// 26/11/2026: a button pressed on a message notification.
class NotificationActionEvent {
  const NotificationActionEvent({required this.markRead, required this.peer, this.text});

  /// "Đã đọc"; else "Trả lời" with [text].
  final bool markRead;

  /// The chat (peer key or group / channel id: 64 lowercase hex).
  final String peer;
  final String? text;

  static final RegExp _peer = RegExp(r'^[0-9a-f]{64}$');

  static NotificationActionEvent? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final action = raw['action'];
    final peer = raw['peer'];
    final text = raw['text'];
    if (peer is! String || !_peer.hasMatch(peer)) return null;
    if (action == 'markRead') return NotificationActionEvent(markRead: true, peer: peer);
    if (action == 'reply' && text is String && text.trim().isNotEmpty) {
      return NotificationActionEvent(markRead: false, peer: peer, text: text.trim());
    }
    return null;
  }
}
