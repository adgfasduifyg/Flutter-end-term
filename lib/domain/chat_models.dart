import 'chat_notice.dart';
import 'file_models.dart';
import 'friend_models.dart';
import 'message_status.dart';

export 'friend_models.dart' show FriendState;

/// Module 4: what a chat-list row opens.
enum ChatKind { direct, group, channel }

/// One row of the chat list ("Đoạn chat"). Plain text, already decrypted.
class ChatSummary {
  const ChatSummary({
    required this.peerPubkey,
    required this.displayName,
    required this.lastMessageText,
    required this.lastMessageAt,
    required this.lastMessageFromMe,
    required this.lastMessageStatus,
    required this.unreadCount,
    required this.isFavorite,
    required this.isBlocked,
    this.kind = ChatKind.direct,
    this.activityAt,
  });

  /// 64-char lowercase hex public key of the other person. Module 4: for a
  /// group or channel ([kind]), the public key of the group or channel.
  final String peerPubkey;

  /// Local name if set, else the nickname the peer sent, else "anonNNNN".
  final String displayName;

  /// Null when the chat was created but no message exists yet.
  final String? lastMessageText;
  final DateTime? lastMessageAt;
  final bool lastMessageFromMe;
  final MessageStatus? lastMessageStatus;
  final int unreadCount;
  final bool isFavorite;
  final bool isBlocked;

  /// Module 4: private chat, group or channel.
  final ChatKind kind;

  /// Module 4: time used to sort the list (newest message, else when the
  /// chat was created). Null: [lastMessageAt].
  final DateTime? activityAt;

  bool get isRoom => kind != ChatKind.direct;
}

/// One bubble in a conversation. Plain text, already decrypted.
class ChatMessage {
  const ChatMessage({
    required this.messageId,
    required this.peerPubkey,
    required this.fromMe,
    required this.text,
    required this.createdAt,
    required this.status,
    this.attachment,
    this.fileState = FileState.none,
    this.notice = ChatNotice.none,
    this.replyTo,
    this.reply,
    this.reactions = const <MessageReactions>[],
  });

  /// Hex id of the NIP-17 rumor (kind 14, kind 15 for a file). Unique per
  /// message. A file still being prepared has a temporary "local-..." id.
  final String messageId;
  final String peerPubkey;
  final bool fromMe;

  /// The text; for a file message the download link (empty while preparing).
  final String text;

  /// Send time chosen by the sender (rumor created_at).
  final DateTime createdAt;
  final MessageStatus status;

  /// Module 2: the file of this message, null for a text message.
  final FileAttachment? attachment;

  /// Module 2: where the file transfer stands ([FileState.none] for text).
  final FileState fileState;

  /// Module 3: a line such as "Lan đã xác nhận khoá của bạn" instead of a
  /// bubble ([ChatNotice.none] for texts and files). [text] is empty then.
  final ChatNotice notice;

  /// 26/11/2026: id of the message this one answers, if any.
  final String? replyTo;

  /// What the quoted message says (null when [replyTo] is null).
  final ReplyPreview? reply;

  /// Emoji reactions, most used first.
  final List<MessageReactions> reactions;

  bool get isFile => attachment != null;

  bool get isNotice => notice != ChatNotice.none;
}

/// Details of a contact for the conversation header and the profile sheet.
class ContactDetails {
  const ContactDetails({
    required this.pubkey,
    required this.npub,
    required this.displayName,
    required this.localName,
    required this.peerNickname,
    required this.isFavorite,
    required this.isBlocked,
    required this.isVerified,
    this.friendState = FriendState.none,
  });

  final String pubkey;
  final String npub;
  final String displayName;

  /// Name the user typed for this contact, if any.
  final String? localName;

  /// Nickname the peer's own Haha app sent inside an encrypted message, if any.
  final String? peerNickname;
  final bool isFavorite;
  final bool isBlocked;

  /// The user compared the safety number with the contact.
  final bool isVerified;

  /// Module 6: friendship (only friends send each other files).
  final FriendState friendState;

  bool get isFriend => friendState == FriendState.friends;
}

/// Connection state shown in Settings ("Đã kết nối"). Never shows relay counts.
enum ConnectionStatus { offline, connecting, connected }

/// Result of checking the permissions Haha needs at every launch.
class PermissionSnapshot {
  const PermissionSnapshot({
    required this.internetAvailable,
    required this.notificationsGranted,
    required this.notificationsPermanentlyDenied,
    required this.batteryOptimizationIgnored,
  });

  final bool internetAvailable;
  final bool notificationsGranted;

  /// The system will not show the dialog again; the app must open Settings.
  /// On Android this can only be learned from a request, so a check usually
  /// reports false: screens just call `PermissionService.requestNotifications`,
  /// which opens the notification settings itself when the dialog is blocked.
  final bool notificationsPermanentlyDenied;
  final bool batteryOptimizationIgnored;

  /// Internet is not a runtime permission, so it does not block the app.
  bool get allGranted => notificationsGranted && batteryOptimizationIgnored;
}

/// Block system (19/11/2026): one row of "Người dùng đã chặn".
class BlockedPerson {
  const BlockedPerson({
    required this.pubkey,
    required this.npub,
    required this.displayName,
    required this.blockedAt,
  });

  /// 64-char lowercase hex public key.
  final String pubkey;
  final String npub;

  /// Current contact name, or the name saved when blocking (the chat may be
  /// deleted), or the anonymous name.
  final String displayName;
  final DateTime blockedAt;
}

/// 26/11/2026: the quoted message shown above a reply.
class ReplyPreview {
  const ReplyPreview({
    required this.text,
    required this.senderName,
    required this.fromMe,
    this.missing = false,
  });

  /// Short text of the quoted message (a file shows its name).
  final String text;
  final String senderName;
  final bool fromMe;

  /// The quoted message is not on this phone (older than this phone's copy).
  final bool missing;
}

/// 26/11/2026: one emoji under a message and who used it.
class MessageReactions {
  const MessageReactions({required this.emoji, required this.count, required this.mine});

  final String emoji;
  final int count;

  /// This phone's user is one of them.
  final bool mine;

  /// Groups reactions stored as {reactor: emoji}; [me] marks ours.
  static List<MessageReactions> summarize(Map<String, String> byReactor, String me) {
    final counts = <String, int>{};
    final mine = <String>{};
    byReactor.forEach((reactor, emoji) {
      if (emoji.isEmpty) return;
      counts[emoji] = (counts[emoji] ?? 0) + 1;
      if (reactor == me) mine.add(emoji);
    });
    final list = <MessageReactions>[
      for (final e in counts.entries)
        MessageReactions(emoji: e.key, count: e.value, mine: mine.contains(e.key)),
    ]..sort((a, b) => b.count.compareTo(a.count));
    return list;
  }
}

/// The emoji offered in the message menu.
const List<String> quickReactions = <String>['👍', '❤️', '😂', '😮', '😢', '🙏'];

/// A reaction must be one short emoji (at most 8 code units: flags, skin
/// tones and ZWJ sequences fit); anything else is dropped.
bool isValidReaction(String emoji) =>
    emoji.isEmpty || (emoji.length <= 16 && !emoji.contains(RegExp(r'[\s\x00-\x1f]')));
