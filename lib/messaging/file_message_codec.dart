import '../domain/file_models.dart';
import '../files/haha_file_format.dart';
import '../nostr/crypto/hex.dart';
import '../nostr/nostr_event.dart';
import '../l10n/l10n.dart';

/// Chuyển [FileAttachment] thành thẻ (tag) của tin nhắn file NIP-17
/// (rumor kind 15) và đọc ngược lại.
///
/// Module 7: file được gửi THẲNG giữa hai máy, không còn link tải nào. Tin
/// nhắn file của Haha trông như sau (rumor, KHÔNG BAO GIỜ đi ra ngoài dạng
/// rõ: nó luôn nằm trong seal + gift wrap như tin nhắn chữ):
///
/// ```json
/// { "kind": 15,
///   "content": "Tệp 20261105153012.pdf, gửi thẳng qua Haha",
///   "tags": [
///     ["p", "<khoá công khai người nhận>"],
///     ["file-type", "application/pdf"],
///     ["encryption-algorithm", "aes-gcm"],
///     ["x", "<SHA-256 của khối mã hoá>"],
///     ["size", "<kích thước file gốc, byte>"],
///     ["haha_file_name", "20261105153012.pdf"],
///     ["haha_expires_at", "<hết hạn chờ gửi, giây unix: lúc gửi + 72 giờ>"],
///     ["haha_transfer", "<mã lần truyền, 32 ký tự hex>"],
///     ["haha_file_key", "p2p-v1"],
///     ["haha_name", "<biệt danh người gửi, nếu có>"] ] }
/// ```
///
/// * Nội dung (content) là một câu dễ đọc cho app NIP-17 khác; Haha không
///   dùng nó.
/// * KHÔNG có khoá giải mã nào trong tin nhắn (NIP-17 có thẻ
///   `decryption-key`, Haha thì không): khoá ngẫu nhiên của file chỉ đi qua
///   kết nối thẳng, đã mã hoá bằng khoá phiên đầu cuối (`lib/p2p/`).
/// * Các thẻ `file-type`, `encryption-algorithm`, `x`, `size` theo NIP-17;
///   các thẻ bắt đầu bằng `haha_` là của riêng Haha.
/// * Tin nhắn file cũ (trước module 7, có link của dịch vụ lưu file trong
///   content và thẻ `haha_link`) vẫn đọc được để hiện lên, nhưng Haha không
///   còn tải gì từ dịch vụ trung gian: chúng là [FileState.unsupported].
class FileMessageCodec {
  FileMessageCodec._();

  static const String fileTypeTag = 'file-type';
  static const String encryptionTag = 'encryption-algorithm';
  static const String hashTag = 'x';
  static const String sizeTag = 'size';
  static const String fileNameTag = 'haha_file_name';
  static const String expiresAtTag = 'haha_expires_at';
  static const String fileKeyTag = 'haha_file_key';
  static const String linkTag = 'haha_link';

  /// Module 7: mã lần truyền thẳng.
  static const String transferTag = 'haha_transfer';

  /// Thuật toán ghi trong thẻ `encryption-algorithm`.
  static const String encryptionAlgorithm = 'aes-gcm';

  /// Tên file dài hơn bị cắt (đủ cho mọi tên file bình thường).
  static const int maxFileNameLength = 120;

  /// Nội dung dài hơn bị coi là không hợp lệ.
  static const int maxUrlLength = 2048;

  /// Tên dùng khi tin nhắn không có tên file (ví dụ do app khác gửi).
  static String get unnamedFile => l10n.attachment;

  /// Nội dung chữ của tin nhắn file gửi thẳng.
  static String contentFor(FileAttachment attachment) =>
      l10n.fileMessageText(attachment.fileName);

  /// Thẻ của một tin nhắn file gửi thẳng đã mã hoá xong (cần
  /// [FileAttachment.transferId] và [FileAttachment.blobSha256]). Không gồm
  /// thẻ "p" và "haha_name": máy nhắn tin tự thêm, giống tin nhắn chữ. Khoá
  /// file ([FileAttachment.fileKey]) không bao giờ có ở đây.
  static List<List<String>> tagsFor(FileAttachment attachment) {
    final hash = attachment.blobSha256;
    final transfer = attachment.transferId;
    if (!attachment.isDirect || hash == null || transfer == null) {
      throw ArgumentError('The file is not ready to be sent');
    }
    final expires = attachment.expiresAt;
    return <List<String>>[
      <String>[fileTypeTag, attachment.mimeType],
      <String>[encryptionTag, encryptionAlgorithm],
      <String>[hashTag, hash],
      <String>[sizeTag, '${attachment.size}'],
      <String>[fileNameTag, attachment.fileName],
      if (expires != null) <String>[expiresAtTag, '${expires.millisecondsSinceEpoch ~/ 1000}'],
      <String>[transferTag, transfer],
      <String>[fileKeyTag, FileKeySchemes.p2pV1],
    ];
  }

  /// Đọc tin nhắn file [rumor] nhận được.
  ///
  /// Trả về null khi tin nhắn trống (bỏ qua như tin nhắn chữ rỗng). Ngược
  /// lại luôn trả về một kết quả để hiện lên màn hình: [FileState.waiting]
  /// khi là file gửi thẳng của Haha đủ thông tin (chờ nối thẳng),
  /// [FileState.unsupported] khi không (file cũ qua dịch vụ lưu file, app
  /// khác gửi, thiếu thông tin, file quá lớn...).
  static ParsedFileMessage? parse(NostrEvent rumor) {
    final content = rumor.content.trim();
    final transfer = rumor.tagValue(transferTag)?.trim().toLowerCase();
    if ((content.isEmpty && transfer == null) || content.length > maxUrlLength) return null;

    final name = cleanFileName(rumor.tagValue(fileNameTag));
    final size = int.tryParse(rumor.tagValue(sizeTag) ?? '');
    final mime = cleanMimeType(rumor.tagValue(fileTypeTag));
    final hash = rumor.tagValue(hashTag)?.trim().toLowerCase();
    final keyScheme = rumor.tagValue(fileKeyTag);
    final seconds = int.tryParse(rumor.tagValue(expiresAtTag) ?? '');
    final expiresAt = seconds != null && seconds > 0
        ? DateTime.fromMillisecondsSinceEpoch(seconds * 1000)
        : null;

    final supported =
        keyScheme == FileKeySchemes.p2pV1 &&
        transfer != null &&
        Hex.isLowercase(transfer, 32) &&
        rumor.tagValue(encryptionTag) == encryptionAlgorithm &&
        hash != null &&
        Hex.isLowercase(hash, 64) &&
        size != null &&
        size >= 0 &&
        size <= FileLimits.maxFileBytes &&
        expiresAt != null;

    final attachment = FileAttachment(
      fileName: name ?? unnamedFile,
      size: size != null && size >= 0 ? size : 0,
      mimeType: mime,
      blobSha256: supported ? hash : null,
      // Người nhận tự tính độ dài khối từ kích thước file gốc, để chặn máy
      // bên kia gửi nhiều dữ liệu hơn.
      blobSize: supported ? HahaFileFormat.encryptedSize(size) : null,
      // Không quá 72 giờ kể từ lúc gửi, dù người gửi ghi hạn dài hơn.
      expiresAt: supported ? _capExpiry(expiresAt, rumor.createdAt) : expiresAt,
      keyScheme: keyScheme ?? '',
      transferId: supported ? transfer : null,
    );
    return ParsedFileMessage(attachment, supported ? FileState.waiting : FileState.unsupported);
  }

  static DateTime _capExpiry(DateTime expiresAt, int createdAtSeconds) {
    final latest = DateTime.fromMillisecondsSinceEpoch(createdAtSeconds * 1000)
        .add(directTransferLifetime + const Duration(minutes: 10));
    return expiresAt.isAfter(latest) ? latest : expiresAt;
  }

  /// Dòng xem trước trong danh sách chat và nội dung thông báo.
  static String previewOf(FileAttachment attachment) => l10n.file2(attachment.fileName);

  /// Bỏ ký tự điều khiển, ký tự đảo chiều chữ (dùng để giả đuôi file, ví dụ
  /// "anh\u202egnp.exe") và dấu gạch chéo (tên không được chứa thư mục);
  /// cắt còn [maxFileNameLength] ký tự. Null khi rỗng.
  static String? cleanFileName(String? raw) {
    if (raw == null) return null;
    var name = raw
        .replaceAll(RegExp(r'[\u0000-\u001f\u007f-\u009f]'), ' ')
        .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '')
        .replaceAll(RegExp(r'[/\\]'), '_')
        .trim();
    if (name == '.' || name == '..') name = '';
    if (name.runes.length > maxFileNameLength) {
      name = String.fromCharCodes(name.runes.take(maxFileNameLength)).trim();
    }
    return name.isEmpty ? null : name;
  }

  /// Loại file hợp lệ dạng "kiểu/kiểu-con"; còn lại là
  /// "application/octet-stream" (dữ liệu nhị phân chung).
  static String cleanMimeType(String? raw) {
    final mime = raw?.trim().toLowerCase();
    if (mime == null ||
        mime.length > 100 ||
        !RegExp(r'^[a-z0-9.+-]+/[a-z0-9.+-]+$').hasMatch(mime)) {
      return 'application/octet-stream';
    }
    return mime;
  }
}

/// Kết quả của [FileMessageCodec.parse].
class ParsedFileMessage {
  const ParsedFileMessage(this.attachment, this.state);

  final FileAttachment attachment;
  final FileState state;
}
