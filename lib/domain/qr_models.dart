/// Module 3: kiểu dữ liệu của màn mã QR (xem `QrService`).
library;

/// Quyền dùng camera để quét mã QR. Chỉ hỏi khi người dùng mở thẻ "Quét mã",
/// không hỏi lúc mở app (xem báo cáo khả thi, mục 8).
enum CameraAccess {
  /// Đã cho phép: hiện camera.
  granted,

  /// Chưa cho phép, Android vẫn hiện hộp thoại xin quyền được.
  denied,

  /// Người dùng đã chặn hẳn ("Không hỏi lại"): chỉ bật được trong Cài đặt.
  permanentlyDenied,
}

/// Lỗi khi chọn ảnh, lưu ảnh hoặc chia sẻ ảnh mã QR.
class QrPlatformException implements Exception {
  const QrPlatformException(this.error, [this.message]);

  final QrPlatformError error;
  final String? message;

  @override
  String toString() => 'QrPlatformException($error${message == null ? '' : ': $message'})';
}

enum QrPlatformError {
  /// Không có màn hình nào đang hiện để mở trình chọn ảnh hay bảng chia sẻ.
  noActivity,

  /// Ảnh không đọc được (hỏng, không phải ảnh, quá lớn).
  unreadable,

  /// Ghi vào bộ nhớ máy lỗi (đầy bộ nhớ...).
  storage,

  /// Lỗi khác.
  failed,
}
