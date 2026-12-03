import '../domain/file_models.dart';
import '../domain/message_status.dart';

/// Phần lưu trữ mà dịch vụ truyền file (`FileTransferServiceImpl`) cần.
/// Bản thật là `IsarMessageStore` (mã hoá mọi thông tin file trước khi lưu);
/// kiểm thử dùng bản trong bộ nhớ.
abstract class FileMessageStore {
  /// Tạo một tin nhắn gửi đi đang "chuẩn bị" ([FileState.preparing],
  /// [MessageStatus.pending]) với id tạm [draftId], để người dùng thấy ngay
  /// bong bóng file trong lúc mã hoá và tải lên. Cập nhật dòng xem trước của
  /// chat ("Tệp: tên file"), tạo liên hệ nếu chưa có.
  Future<void> saveOutgoingFileDraft({
    required String draftId,
    required String peerPubkey,
    required FileAttachment attachment,
    required DateTime createdAt,
  });

  /// Tin nhắn file [messageId], hoặc null khi không có (hoặc không phải file).
  Future<FileMessageRecord?> getFileMessage(String messageId);

  /// Đổi trạng thái file của [messageId], và thay thông tin file khi có
  /// [attachment]. Với tin nhắn của mình đang chuẩn bị:
  /// [FileState.uploadFailed] cũng chuyển tin nhắn sang
  /// [MessageStatus.failed] (dấu đỏ, nút gửi lại), [FileState.preparing] đưa
  /// nó về [MessageStatus.pending]. Trả về false khi không còn tin nhắn đó.
  Future<bool> updateFileState(String messageId, FileState state, {FileAttachment? attachment});

  /// Các tin nhắn file có trạng thái nằm trong [states] (và của mình hay của
  /// người khác theo [fromMe], null = cả hai), cũ nhất trước.
  Future<List<FileMessageRecord>> fileMessagesIn(Set<FileState> states, {bool? fromMe});

  /// Xoá bản nháp file chưa gửi được ([FileState.preparing] hoặc
  /// [FileState.uploadFailed]) khi người dùng bấm "Huỷ gửi". Dòng xem trước
  /// của chat quay về tin nhắn trước đó. Trả về false khi không xoá gì.
  Future<bool> deleteFileDraft(String draftId);

  /// Module 6: [peerPubkey] là bạn bè (hai bên cùng xác nhận) và không bị
  /// chặn. Chỉ bạn bè mới gửi và nhận file của nhau.
  Future<bool> isFriend(String peerPubkey);

  /// Mã băm SHA-256 của mọi khối mà một tin nhắn còn trong máy đang dùng.
  /// Khối nào trong thư mục cache không có trong tập này là "mồ côi" (chat
  /// đã xoá...) và được dọn đi.
  Future<Set<String>> referencedBlobHashes();
}

/// Một tin nhắn file đã giải mã, cho dịch vụ truyền file.
class FileMessageRecord {
  const FileMessageRecord({
    required this.messageId,
    required this.peerPubkey,
    required this.fromMe,
    required this.createdAt,
    required this.status,
    required this.fileState,
    required this.attachment,
  });

  final String messageId;
  final String peerPubkey;
  final bool fromMe;
  final DateTime createdAt;
  final MessageStatus status;
  final FileState fileState;
  final FileAttachment attachment;
}
