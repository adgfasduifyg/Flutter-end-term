import 'package:flutter/widgets.dart' show StringCharacters;

import '../core/theme/app_colors.dart';
import '../domain/color_theme.dart';
import '../domain/services.dart';
import '../platform/android_bridge.dart';
import '../l10n/l10n.dart';

/// [NotificationService] backed by Kotlin notifications (one per chat; the
/// Android tag is an HMAC of the peer public key, never the key itself). On a
/// lock screen that hides sensitive content Android shows the public version
/// "Bạn có tin nhắn mới"; [showIncomingMessage] decides what the notification
/// itself shows.
class NotificationServiceImpl implements NotificationService {
  NotificationServiceImpl({required this._bridge});

  /// 26/11/2026: false while the app lock is on (a reply from the
  /// notification would skip the lock). Set by the bootstrap.
  bool Function() replyAllowed = () => true;

  /// Title when the content is hidden (the app name, not the sender).
  static const String hiddenTitle = 'Haha';

  /// Text when the content is hidden.
  static String get hiddenBody => l10n.youHaveANewMessage;

  /// Longest text shown in a notification, in characters (graphemes).
  static const int maxBodyLength = 200;

  final AndroidBridge _bridge;

  /// Peer public keys of notifications tapped while the app is running.
  /// (A tap that opened the app is read with [takeLaunchChat].)
  @override
  Stream<String> get taps => _bridge.notificationTaps;

  @override
  Future<void> showIncomingMessage({
    required String peerPubkey,
    required String senderName,
    required String text,
    required bool hideContent,
  }) {
    final content = notificationContent(
      senderName: senderName,
      text: text,
      hideContent: hideContent,
    );
    return _bridge.showMessageNotification(
      peer: peerPubkey,
      title: content.title,
      body: content.body,
      readLabel: l10n.notifMarkRead,
      replyLabel: replyAllowed() ? l10n.notifReply : null,
      replyHint: l10n.notifReplyHint,
    );
  }

  @override
  Stream<NotificationReply> get actions => _bridge.notificationActions.map(_toReply);

  @override
  Future<List<NotificationReply>> takePendingActions() async =>
      (await _bridge.takeNotificationActions()).map(_toReply).toList();

  static NotificationReply _toReply(NotificationActionEvent e) =>
      NotificationReply(chatId: e.peer, text: e.markRead ? null : e.text);

  @override
  Future<void> applyNativeTexts() => _bridge.setNativeTexts(<String, String>{
    'channelMessages': l10n.nativeChannelMessages,
    'channelMessagesDescription': l10n.nativeChannelMessagesDescription,
    'channelKeepAlive': l10n.nativeChannelKeepAlive,
    'channelKeepAliveDescription': l10n.nativeChannelKeepAliveDescription,
    'keepAlive': l10n.nativeKeepAlive,
    'publicTitle': hiddenTitle,
    'publicText': hiddenBody,
    // Module 10: Android tints the notification icon with the theme colour.
    'accentColor': ColorTheme.hexOf(AppColors.accent),
  });

  @override
  Future<void> cancelForChat(String peerPubkey) => _bridge.cancelNotification(peerPubkey);

  @override
  Future<void> cancelAll() => _bridge.cancelAllNotifications();

  @override
  Future<String?> takeLaunchChat() => _bridge.takeLaunchPeer();

  /// Title and text of a message notification.
  static ({String title, String body}) notificationContent({
    required String senderName,
    required String text,
    required bool hideContent,
  }) {
    if (hideContent) return (title: hiddenTitle, body: hiddenBody);
    final name = senderName.trim();
    final body = shorten(text.trim());
    return (title: name.isEmpty ? hiddenTitle : name, body: body.isEmpty ? hiddenBody : body);
  }

  /// Cuts [text] to [maxBodyLength] characters, the last one being "…".
  /// Counts graphemes, so emoji and accented letters are never split.
  static String shorten(String text) {
    final chars = text.characters;
    if (chars.length <= maxBodyLength) return text;
    return '${chars.take(maxBodyLength - 1)}…';
  }
}
