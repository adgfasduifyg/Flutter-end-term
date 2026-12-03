import 'dart:async';
import 'dart:io';

import 'package:permission_handler/permission_handler.dart' as ph;

import '../domain/chat_models.dart';
import '../domain/services.dart';
import '../platform/android_bridge.dart';

/// [PermissionService] with permission_handler (notifications, battery
/// dialog) and the "haha/platform" channel (settings pages, network state).
class PermissionServiceImpl implements PermissionService {
  /// [relayProbe] replaces the TCP check of [checkInternet] (tests only).
  PermissionServiceImpl({required this._bridge, Future<bool> Function()? relayProbe})
    : _relayProbe = relayProbe ?? _connectToRelay;

  /// Relay used to confirm the phone is online when Android is not sure:
  /// one of the built-in relays, so no extra server sees the phone's IP.
  static const String probeHost = 'nos.lol';
  static const int probePort = 443;
  static const Duration probeTimeout = Duration(seconds: 5);

  final AndroidBridge _bridge;
  final Future<bool> Function() _relayProbe;

  /// Module 5: false while the user chose Tor, so [checkInternet] never
  /// opens a direct connection to a relay (it would show the phone's IP
  /// address to it). Set by `createAppServices`.
  bool Function() directProbeAllowed = () => true;

  @override
  Future<PermissionSnapshot> check({bool probeInternet = true}) async {
    final (internet, notification, battery) = await (
      probeInternet ? checkInternet() : Future<bool>.value(true),
      _notificationStatus(),
      _bridge.isIgnoringBatteryOptimizations(),
    ).wait;
    return PermissionSnapshot(
      internetAvailable: internet,
      notificationsGranted: notification.isGranted,
      // On Android a status check never says "permanently denied" (only a
      // request can), so this is usually false; requestNotifications copes.
      notificationsPermanentlyDenied: notification.isPermanentlyDenied,
      batteryOptimizationIgnored: battery,
    );
  }

  @override
  Future<bool> requestNotifications() async {
    if ((await _notificationStatus()).isGranted) return true;
    ph.PermissionStatus result;
    try {
      result = await ph.Permission.notification.request();
    } catch (_) {
      // No activity attached, or another request is running.
      return false;
    }
    if (result.isGranted) return true;
    // Blocked for good, or Android 12 and below where there is no dialog and
    // notifications were turned off by the user: only Settings can help.
    if (result.isPermanentlyDenied || !await _canAskAgain()) {
      await _bridge.openAppNotificationSettings();
    }
    return false;
  }

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (await _bridge.isIgnoringBatteryOptimizations()) return true;
    try {
      // Opens the system dialog and waits for the answer.
      final status = await ph.Permission.ignoreBatteryOptimizations.request();
      if (status.isGranted) return true;
    } catch (_) {
      // Fall through to the direct check.
    }
    return _bridge.isIgnoringBatteryOptimizations();
  }

  @override
  Future<void> openBatterySettings() => _bridge.openBatteryOptimizationSettings();

  @override
  Future<void> openAppSettings() async {
    try {
      await ph.openAppSettings();
    } catch (_) {
      // Nothing else to open.
    }
  }

  @override
  Future<bool> checkInternet() async {
    if (await _bridge.isNetworkAvailable()) return true;
    if (!directProbeAllowed()) return false;
    // Android may not have validated the network yet (or cannot reach its
    // own check server): try a relay directly.
    return _relayProbe();
  }

  Future<ph.PermissionStatus> _notificationStatus() async {
    try {
      return await ph.Permission.notification.status;
    } catch (_) {
      return ph.PermissionStatus.denied;
    }
  }

  /// Whether Android would show the notification dialog again.
  Future<bool> _canAskAgain() async {
    try {
      return await ph.Permission.notification.shouldShowRequestRationale;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _connectToRelay() async {
    final connecting = Socket.connect(probeHost, probePort, timeout: probeTimeout);
    try {
      // The outer timeout also covers the DNS lookup.
      final socket = await connecting.timeout(probeTimeout);
      socket.destroy();
      return true;
    } on TimeoutException {
      // Close the socket if it still connects later.
      unawaited(connecting.then((s) => s.destroy(), onError: (Object _) {}));
      return false;
    } catch (_) {
      return false;
    }
  }
}
