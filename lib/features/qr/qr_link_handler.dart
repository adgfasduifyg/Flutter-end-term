import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../nostr/contact_link.dart';
import 'scanned_contact_sheet.dart';
import '../../l10n/l10n.dart';

/// Module 3: Haha làm gì với một đoạn chữ đọc được từ mã QR (camera, ảnh
/// trong thư viện) hoặc với một link haha:// mở Haha từ app khác.

/// Loại nội dung của một mã QR, xem [classifyScannedText].
sealed class ScannedText {
  const ScannedText();
}

/// Mã của một người (link `haha://contact/npub1...`, hoặc npub, nprofile,
/// nostr:, khoá hex của app Nostr khác).
final class ScannedContact extends ScannedText {
  const ScannedContact(this.peer);

  /// Khoá công khai hex chữ thường.
  final String peer;
}

/// Mã QR của chính người dùng.
final class ScannedOwnCode extends ScannedText {
  const ScannedOwnCode();
}

/// Link `haha://group/...` hoặc `haha://channel/...` (nhóm riêng tư, kênh
/// công khai: module 4).
final class ScannedGroupOrChannel extends ScannedText {
  const ScannedGroupOrChannel(this.host, this.raw);

  /// `group` hoặc `channel`.
  final String host;
  final String raw;
}

/// Bất kỳ thứ gì khác: link web, chữ, mã của app khác, link haha:// lạ.
final class ScannedOther extends ScannedText {
  const ScannedOther();
}

/// Phân loại [raw]. [myPublicKey] là khoá của người dùng (hex), để nhận ra
/// khi họ quét mã của chính mình.
ScannedText classifyScannedText(String raw, {String? myPublicKey}) {
  final peer = ContactLink.parse(raw)?.toLowerCase();
  if (peer != null) {
    return peer == myPublicKey?.toLowerCase() ? const ScannedOwnCode() : ScannedContact(peer);
  }
  final host = ContactLink.appLinkHost(raw);
  if (host == 'group' || host == 'channel') return ScannedGroupOrChannel(host!, raw.trim());
  return const ScannedOther();
}

/// Xử lý [raw] vừa quét hoặc vừa mở bằng link:
/// - mã của một người: hiện bảng xác nhận ([showScannedContactSheet]); bấm
///   "Kết nối" thì xác nhận khoá, báo cho người kia và mở đoạn chat;
/// - mã nhóm/kênh: mở "Tham gia nhóm" / "Theo dõi kênh" với mã điền sẵn;
/// - mã của chính mình, mã lạ: báo một dòng ở cuối màn hình.
///
/// Xong khi bảng xác nhận đã đóng (hoặc ngay sau khi báo). [context] phải ở
/// dưới Navigator của app (một màn hình, hoặc overlay của Navigator).
Future<void> openScannedText(BuildContext context, String raw) async {
  final s = AppScope.of(context);
  final me = s.identity.hasIdentity ? s.identity.publicKeyHex : null;
  switch (classifyScannedText(raw, myPublicKey: me)) {
    case ScannedContact(:final peer):
      final confirmed = await showScannedContactSheet(context, peer);
      if (confirmed && context.mounted) openChatAfterScan(Navigator.of(context), peer);
    case ScannedOwnCode():
      showScanMessage(context, l10n.thisIsYourOwnQrCode);
    case ScannedGroupOrChannel(:final host):
      // Module 4: màn "Tham gia nhóm" / "Theo dõi kênh" với mã đã điền sẵn,
      // ngay trên danh sách chat như khi quét mã của một người.
      Navigator.of(context).pushNamedAndRemoveUntil(
        host == 'group' ? AppRoutes.joinGroup : AppRoutes.followChannel,
        (route) => route.settings.name == AppRoutes.chats || route.isFirst,
        arguments: raw,
      );
    case ScannedOther():
      showScanMessage(context, l10n.thisIsNotAHahaQr);
  }
}

/// Mở đoạn chat với [peer] ngay trên danh sách chat: các màn ở giữa (mã QR,
/// tài khoản, tin nhắn mới) được bỏ, nên nút quay lại về thẳng "Đoạn chat".
void openChatAfterScan(NavigatorState navigator, String peer) {
  navigator.pushNamedAndRemoveUntil(
    AppRoutes.conversation,
    (route) => route.settings.name == AppRoutes.chats || route.isFirst,
    arguments: peer,
  );
}

/// Một dòng báo ngắn ở cuối màn hình, thay dòng đang hiện (camera đọc mã
/// liên tục, không để các dòng xếp hàng).
void showScanMessage(BuildContext context, String text) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
