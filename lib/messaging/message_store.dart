import '../domain/chat_notice.dart';
import '../domain/file_models.dart';
import '../domain/friend_models.dart';
import '../domain/message_status.dart';

/// Storage used by the messaging engine. Plain-text API: the Isar
/// implementation (`data/repositories/isar_message_store.dart`) encrypts the
/// text before saving. Tests use an in-memory implementation.
///
/// Kept free of Flutter imports so the engine runs in plain Dart tests.
abstract class MessageStore {
  /// Gift-wrap event ids (kind 1059) already handled.
  Future<bool> isEventProcessed(String eventId);
  Future<void> markEventProcessed(String eventId);

  /// Saves an incoming private message and updates the chat summary.
  /// Creates the contact if needed. Increments the unread counter when
  /// [countAsUnread] is true. Returns false (and changes nothing) if a
  /// message with the same id already exists.
  Future<bool> saveIncoming(IncomingRecord record, {required bool countAsUnread});

  /// Saves a new outgoing message with status [MessageStatus.pending] and
  /// updates the chat summary. Creates the contact if needed.
  Future<void> saveOutgoing(OutgoingRecord record);

  Future<OutgoingRecord?> getOutgoing(String messageId);

  /// Outgoing messages still [MessageStatus.pending] (sent again on reconnect).
  Future<List<OutgoingRecord>> pendingOutgoing();

  /// Moves an outgoing message forward: pending -> sent, or pending ->
  /// failed, failed -> pending (retry), failed -> sent. Sent is final.
  Future<void> updateOutgoingStatus(String messageId, MessageStatus status);

  /// 26/11/2026: a reaction to [messageId] in the chat with [peerPubkey],
  /// ours when [mine], else the peer's (empty [emoji] takes it back). False
  /// when the message is not in that chat.
  Future<bool> setReaction(String peerPubkey, String messageId, String emoji, {required bool mine});

  Future<bool> isBlocked(String peerPubkey);

  /// The peer's NIP-17 inbox relays (kind 10050) and when they were fetched.
  Future<(List<String>, DateTime?)> inboxRelays(String peerPubkey);
  Future<void> setInboxRelays(String peerPubkey, List<String> relays);

  /// Unix seconds; see `AppSettings.lastInboxSyncAt`.
  Future<int> lastInboxSync();
  Future<void> setLastInboxSync(int unixSeconds);

  Future<bool> inboxRelayListPublished();
  Future<void> setInboxRelayListPublished(bool value);

  /// Module 6: friendship with [peerPubkey] ([FriendRecord.none] when the
  /// contact does not exist).
  Future<FriendRecord> friendOf(String peerPubkey);

  /// Module 6: saves the friendship with [peerPubkey] (creates the contact
  /// if needed). [peerSignalAt] moves `FriendRecord.peerSignalAt` forward
  /// (never back).
  Future<void> setFriendState(String peerPubkey, FriendState state, {int? peerSignalAt});

  /// Module 2: biến bản nháp file [draftId] (tạo bởi
  /// `FileMessageStore.saveOutgoingFileDraft`, đang ở [FileState.preparing])
  /// thành tin nhắn file thật [record]: đổi sang id của rumor kind 15, lưu
  /// rumor để gửi lại được, lưu [attachment] (đã có link và hạn), trạng thái
  /// file thành [FileState.uploaded], tin nhắn vẫn [MessageStatus.pending].
  ///
  /// Trả về false (không đổi gì) khi bản nháp không còn hoặc không còn ở
  /// trạng thái chuẩn bị (người dùng đã huỷ, đã xoá chat, đã xoá dữ liệu):
  /// khi đó tin nhắn KHÔNG được gửi đi.
  Future<bool> completeOutgoingFile(
    String draftId,
    OutgoingRecord record,
    FileAttachment attachment,
  );

  /// 28/11/2026: secret protocol state (prekeys, Double Ratchet sessions,
  /// contacts' prekey bundles), stored encrypted. [key] is "group:name";
  /// [readStateGroup] lists every value of one group.
  Future<String?> readState(String key);

  /// Saves [value] under [key], or deletes the row when [value] is null.
  Future<void> writeState(String key, String? value);

  Future<List<String>> readStateGroup(String group);
}

class IncomingRecord {
  const IncomingRecord({
    required this.messageId,
    required this.peerPubkey,
    required this.text,
    required this.createdAt,
    this.peerNickname,
    this.attachment,
    this.fileState = FileState.none,
    this.notice = ChatNotice.none,
    this.replyTo,
  });

  final String messageId;
  final String peerPubkey;

  /// The message text; for a file message (kind 15) the download link.
  final String text;
  final DateTime createdAt;

  /// Nickname sent by the peer's Haha app (tag "haha_name"), if any.
  final String? peerNickname;

  /// Module 2: thông tin file của tin nhắn kind 15 (null với tin nhắn chữ).
  final FileAttachment? attachment;

  /// Module 2: [FileState.waiting] (sẽ tự tải về) hoặc [FileState.unsupported].
  final FileState fileState;

  /// Module 3: [ChatNotice.keyConfirmed] cho thông báo "đã xác nhận khoá"
  /// (kind 1815, nội dung rỗng); [ChatNotice.none] cho tin nhắn thường.
  final ChatNotice notice;

  /// 26/11/2026: the message this one answers.
  final String? replyTo;
}

class OutgoingRecord {
  const OutgoingRecord({
    required this.messageId,
    required this.peerPubkey,
    required this.text,
    required this.createdAt,
    required this.rumorJson,
    this.status = MessageStatus.pending,
    this.notice = ChatNotice.none,
    this.replyTo,
  });

  final String messageId;
  final String peerPubkey;
  final String text;
  final DateTime createdAt;

  /// Unsigned kind-14 rumor as JSON (re-wrapped as-is on retry).
  final String rumorJson;
  final MessageStatus status;

  /// 26/11/2026: the message this one answers.
  final String? replyTo;

  /// Module 3: [ChatNotice.keyConfirmed] for a key confirmation (kind 1815).
  final ChatNotice notice;
}
