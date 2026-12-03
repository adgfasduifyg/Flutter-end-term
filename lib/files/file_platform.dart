import 'dart:typed_data';

import '../domain/file_models.dart';
import 'cancel_signal.dart';

export 'cancel_signal.dart';

/// Phần việc với file mà điện thoại làm (bản Android: `AndroidFilePlatform`
/// gọi mã Kotlin qua kênh "haha/files"; kiểm thử dùng `DartFilePlatform`).
///
/// Mã hoá và giải mã nằm ở đây chứ không ở Dart vì file có thể tới 500 MB:
/// Kotlin dùng AES-GCM bằng phần cứng của điện thoại (xem
/// `HahaFileCipher.kt`). Khoá file luôn do Dart tính và đưa sang; phía này
/// không bao giờ thấy khoá riêng tư Nostr.
abstract class FilePlatform {
  /// Mở trình chọn file của hệ thống. Null khi người dùng không chọn gì.
  Future<PickedFile?> pickFile();

  /// Thư mục cache chứa các khối mã hoá (Android có thể tự dọn khi thiếu
  /// chỗ; app tự tải lại khi cần).
  Future<String> blobDirectory();

  /// Mã hoá file [source] (content:// của Android, hoặc đường dẫn file khi
  /// kiểm thử) thành khối [blobPath] theo định dạng `HahaFileFormat`.
  /// Dừng với [FilePlatformError.tooLarge] khi file dài hơn [maxPlainSize].
  Future<EncryptedFile> encryptToBlob({
    required String source,
    required String blobPath,
    required Uint8List key,
    required Uint8List salt,
    required Uint8List noncePrefix,
    required int maxPlainSize,
    void Function(double fraction)? onProgress,
    CancelSignal? cancel,
  });

  /// Giải mã khối [blobPath] và lưu file gốc tên [fileName] vào thư mục
  /// Download/Haha. File chỉ hiện ra trong Download khi đã giải mã đúng hết.
  /// Trả về nơi đã lưu, ví dụ "Download/Haha/Bao cao.pdf".
  Future<String> saveToDownloads({
    required String blobPath,
    required Uint8List key,
    required String fileName,
    required String mimeType,
    void Function(double fraction)? onProgress,
  });

  /// Giải mã khối [blobPath] vào bộ nhớ RAM (không ghi ra đĩa) để xem trước
  /// ảnh trong khung chat. Ném [FilePlatformException] loại
  /// [FilePlatformError.tooLarge] khi file gốc dài hơn [maxPlainSize], loại
  /// [FilePlatformError.badBlob] khi khối hỏng hoặc sai khoá.
  Future<Uint8List> decryptToMemory({
    required String blobPath,
    required Uint8List key,
    required int maxPlainSize,
  });

  /// Xoá khẩn cấp: xoá mọi file Haha đã lưu vào Download/Haha (kể cả file
  /// đang lưu dở) và thư mục đó nếu đã trống. Việc lưu đang chạy bị huỷ
  /// trước. Trả về số file đã xoá.
  ///
  /// Trên Android chỉ xoá được file do chính Haha tạo (MediaStore ghi Haha
  /// là chủ). File người dùng tự chép vào thư mục đó bằng app khác, hoặc file
  /// Haha lưu trước khi app bị gỡ cài đặt / xoá dữ liệu trong Cài đặt của
  /// Android, thì Haha không thấy và không xoá được.
  /// 26/11/2026: decrypts the blob into [outPath], a file in the app's
  /// private cache, for the video and audio player. The caller deletes it
  /// when the player closes. [FilePlatformError.badBlob] for a damaged blob
  /// or a wrong key (no partial file is left).
  Future<void> decryptToFile({
    required String blobPath,
    required Uint8List key,
    required String outPath,
    void Function(double fraction)? onProgress,
  });

  Future<int> deleteSavedFiles();
}

/// Kết quả mã hoá một file.
class EncryptedFile {
  const EncryptedFile({required this.sha256Hex, required this.blobSize, required this.plainSize});

  /// SHA-256 (hex chữ thường) của khối mã hoá.
  final String sha256Hex;
  final int blobSize;

  /// Số byte thật của file gốc đã đọc (có thể khác số Android báo lúc chọn).
  final int plainSize;
}

enum FilePlatformError {
  /// File gốc dài hơn giới hạn 500 MB.
  tooLarge,

  /// Không đọc được file gốc (đã bị xoá, mất quyền đọc...).
  unreadable,

  /// Khối mã hoá hỏng hoặc khoá không đúng: không giải mã được.
  badBlob,

  /// Không ghi được vào bộ nhớ (đầy bộ nhớ...).
  storage,

  /// Đã huỷ.
  cancelled,

  /// Lỗi khác.
  failed,
}

class FilePlatformException implements Exception {
  const FilePlatformException(this.error, [this.detail]);

  final FilePlatformError error;
  final String? detail;

  @override
  String toString() => 'FilePlatformException(${error.name})${detail == null ? '' : ': $detail'}';
}
