import 'nip19.dart';

/// Module 3: link nằm trong mã QR của Haha.
///
/// Mã QR của một người chứa link riêng của Haha với khoá công khai của họ:
///
///     haha://contact/npub1...
///
/// AndroidManifest.xml khai báo Haha mở các link `haha://contact/...`, nên
/// máy quét nào đưa ra nút "Mở" cho link này (camera của nhiều hãng, các app
/// quét mã) sẽ mở thẳng Haha. Chị đã chọn không dùng trang web (29/10/2026):
/// camera thường và Google Lens có thể chỉ hiện link dạng chữ mà không mở
/// được, khi đó dùng máy quét trong Haha (tab "Quét mã").
///
/// Link chỉ chứa khoá công khai (npub có mã kiểm tra), không có biệt danh
/// hay dữ liệu nào khác.
///
/// Máy quét trong Haha đọc được link `haha://` và cả mã QR của các app Nostr
/// khác (`nostr:npub1...`, `npub1...`, `nprofile1...`, khoá hex 64 ký tự).
class ContactLink {
  ContactLink._();

  /// Phần đầu của link: `haha://contact/`. Muốn đổi thì sửa ở đây VÀ ở
  /// `android:scheme`, `android:host` trong android/app/src/main/AndroidManifest.xml.
  static const String appScheme = 'haha';
  static const String appHost = 'contact';

  /// Nội dung dài hơn chừng này chắc chắn không phải mã của Haha (một
  /// nprofile có vài relay vẫn ngắn hơn nhiều). Chặn sớm để không phải xử
  /// lý chuỗi rất dài đọc từ một mã QR lạ.
  static const int maxLength = 2000;

  /// Link `haha://contact/npub1...` đặt trong mã QR của [publicKeyHex]
  /// (64 ký tự hex). Ném [ArgumentError] khi khoá không hợp lệ.
  static String linkFor(String publicKeyHex) =>
      '$appScheme://$appHost/${Nip19.encodeNpub(publicKeyHex)}';

  /// Đọc khoá công khai từ nội dung một mã QR hoặc một link mở Haha.
  ///
  /// Trả về khoá hex chữ thường, hoặc null khi nội dung không phải mã của
  /// một người (link khác, mã nhóm, chữ bất kỳ, khoá sai). Không bao giờ ném
  /// lỗi.
  static String? parse(String raw) {
    final text = raw.trim();
    if (text.isEmpty || text.length > maxLength) return null;
    if (text.toLowerCase().startsWith('$appScheme:')) {
      try {
        return _parseAppLink(text);
      } on FormatException {
        // Dấu % viết sai: Uri giải mã đường dẫn và báo lỗi.
        return null;
      } on ArgumentError {
        return null;
      }
    }
    // npub1..., nprofile1..., nostr:npub1..., nostr:nprofile1..., hex.
    return Nip19.parsePublicKey(text);
  }

  /// Phần "host" (chữ thường) của một link `haha://...`, ví dụ `contact`,
  /// hoặc null khi [raw] không phải link của Haha. Dùng để nhận ra các loại
  /// link khác của Haha (mã nhóm, mã kênh) mà [parse] không đọc.
  static String? appLinkHost(String raw) {
    final text = raw.trim();
    if (text.isEmpty || text.length > maxLength) return null;
    if (!text.toLowerCase().startsWith('$appScheme:')) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme.toLowerCase() != appScheme || uri.host.isEmpty) return null;
    return uri.host.toLowerCase();
  }

  /// `haha://contact/npub1...` (chữ hoa hay thường đều được).
  static String? _parseAppLink(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme.toLowerCase() != appScheme) return null;
    if (uri.host.toLowerCase() != appHost) return null;
    if (uri.hasQuery || uri.hasFragment) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 1) return null;
    // Chỉ nhận npub hoặc nprofile (có mã kiểm tra), không nhận khoá hex.
    final key = segments.single.trim();
    final lower = key.toLowerCase();
    if (!lower.startsWith('npub1') && !lower.startsWith('nprofile1')) return null;
    return Nip19.parsePublicKey(key);
  }
}
