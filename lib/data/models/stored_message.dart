import 'package:isar_community/isar.dart';

import '../../domain/chat_notice.dart';
import '../../domain/file_models.dart';
import '../../domain/message_status.dart';

part 'stored_message.g.dart';

/// A private message saved on the phone. The text is never stored in clear:
/// Isar has no built-in encryption, so [contentCipher] is AES-256-GCM
/// encrypted with a key kept in Android Keystore-backed secure storage.
@collection
class StoredMessage {
  Id id = Isar.autoIncrement;

  /// Hex id of the NIP-17 rumor (kind 14, or kind 15 for a file). A file
  /// still being encrypted or uploaded has a local id "local-..." until its
  /// rumor exists (see `IsarMessageStore.completeOutgoingFile`).
  /// Blind index of the message id (column "messageId").
  @Name('messageId')
  @Index(unique: true)
  late String messageIndex;

  /// Blind index of the peer's public key (column "peerPubkey").
  @Name('peerPubkey')
  @Index(composite: [CompositeIndex('createdAt')])
  late String peerIndex;

  /// 28/11/2026: the fields below marked "sealed" are kept in
  /// [sealedCipher] (AES-GCM JSON under the at-rest key, see
  /// `sealed_rows.dart`); lookup columns hold a keyed hash (blind index), so
  /// a copy of the database file alone shows no key, id or name.
  List<byte>? sealedCipher;

  /// Sealed: the message id.
  @ignore
  late String messageId;

  /// Sealed: the peer's public key.
  @ignore
  late String peerPubkey;

  /// Sealed: id of the message this one answers (26/11/2026).
  @ignore
  String? replyTo;

  /// Written in clear before 28/11/2026 (read once by the migration).
  @Name('replyTo')
  String? legacyReplyTo;

  late bool fromMe;

  /// Encrypted UTF-8 text. For a file message: the download link (empty
  /// while the file is still being prepared).
  late List<byte> contentCipher;

  /// Send time chosen by the sender (rumor created_at).
  late DateTime createdAt;

  /// When this phone saved it.
  late DateTime storedAt;

  @Enumerated(EnumType.ordinal)
  late MessageStatus status;

  /// Outgoing only: the exact rumor JSON, encrypted, so a retry re-wraps the
  /// same rumor (same id) instead of creating a duplicate message.
  List<byte>? rumorCipher;

  DateTime? sentAt;

  // --- Module 2: chia sẻ file qua easysend ---

  /// Trạng thái truyền file ([FileState.none] cho tin nhắn chữ). Lưu theo số
  /// thứ tự: các tin nhắn cũ của module 1 không có trường này nên đọc ra 0,
  /// tức là [FileState.none]. Có chỉ mục để tìm nhanh các file cần tải về.
  @Index()
  @Enumerated(EnumType.ordinal)
  FileState fileState = FileState.none;

  /// Thông tin file ([FileAttachment] dạng JSON: tên, kích thước, loại, link,
  /// mã băm, hạn), được mã hoá AES-256-GCM như [contentCipher]. Null với tin
  /// nhắn chữ.
  List<byte>? fileCipher;

  // --- Module 3: mã QR và thông báo "đã xác nhận khoá" ---

  /// Loại tin nhắn hệ thống ([ChatNotice.none] cho tin nhắn chữ và file).
  /// Lưu theo số thứ tự: tin nhắn cũ của module 1, 2 đọc ra 0 = none. Với
  /// [ChatNotice.keyConfirmed], [contentCipher] là chuỗi rỗng đã mã hoá.
  @Enumerated(EnumType.ordinal)
  ChatNotice notice = ChatNotice.none;

  // --- 26/11/2026: replies and reactions ---

  /// Reactions as JSON {reactor pubkey: emoji}, encrypted at rest.
  List<byte>? reactionsCipher;
}
