/// State of a message, shown as a tick in the chat.
///
/// Outgoing: [pending] (clock) -> [sent] (one tick: at least one relay
/// answered OK) or [failed] (no relay accepted it within 30 seconds; the
/// user can retry). Incoming messages are always [received].
///
/// 28/11/2026: read receipts are gone (user request: the relay must not
/// learn when a message is read), so HaHa never knows whether the other
/// phone got a message, and [sent] is final. The two values with a
/// `legacy` name only exist so that rows written by older versions (which
/// had "delivered" and "expired") are still read: they count as [sent].
///
/// Stored in Isar by index, so only append new values at the end.
enum MessageStatus { pending, sent, legacyDelivered, failed, received, legacyExpired }

extension MessageStatusRetry on MessageStatus {
  /// Own message the user can send again (tap): only a failed one.
  bool get canRetry => this == MessageStatus.failed;

  /// [MessageStatus.legacyDelivered] and [MessageStatus.legacyExpired]
  /// (old rows) read as [MessageStatus.sent]; every other value as itself.
  MessageStatus get normalized => switch (this) {
    MessageStatus.legacyDelivered || MessageStatus.legacyExpired => MessageStatus.sent,
    _ => this,
  };
}
