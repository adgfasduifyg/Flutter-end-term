import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/qr_code_view.dart';
import '../../domain/qr_models.dart';
import '../../domain/services.dart';
import '../../nostr/contact_link.dart';
import 'qr_format.dart';
import '../../l10n/l10n.dart';

/// Hàm vẽ ảnh PNG của mã QR (thay được trong kiểm thử, vì vẽ ảnh thật cần
/// chạy ngoài thời gian giả của widget test).
typedef QrPngRenderer = Future<Uint8List> Function({
  required String data,
  String? title,
  String? caption,
});

/// Module 3, khung 18 "Mã của tôi": mã QR chứa link `haha://contact/<npub>`
/// của người dùng, tên "@biệt danh", npub rút gọn và ba nút "Sao chép",
/// "Chia sẻ", "Lưu ảnh".
///
/// Câu gợi ý của Figma nói "hoặc thêm bạn vào nhóm"; bản này chưa có nhóm
/// nên chỉ còn "Quét mã để nhắn tin với bạn".
class MyQrTab extends StatefulWidget {
  const MyQrTab({super.key, this.renderPng = _defaultRender});

  final QrPngRenderer renderPng;

  static Future<Uint8List> _defaultRender({required String data, String? title, String? caption}) =>
      renderQrPng(data: data, title: title, caption: caption);

  /// Kích thước thẻ trắng và mã QR trong Figma (mã cách mép thẻ 34).
  static const double cardSize = 300;
  static const double codeSize = 232;

  /// Tên file của ảnh lưu và ảnh chia sẻ. Trùng tên thì Android tự thêm
  /// " (1)". Không chứa biệt danh: tên file hiện trong thư viện ảnh.
  static const String imageFileName = 'Haha-QR.png';

  @override
  State<MyQrTab> createState() => _MyQrTabState();
}

class _MyQrTabState extends State<MyQrTab> {
  /// Đang vẽ ảnh để chia sẻ hoặc lưu: hai nút đó tạm tắt.
  bool _busy = false;

  String _nameOf(IdentityService identity, String? nickname) {
    final nick = nickname?.trim();
    return (nick == null || nick.isEmpty) ? identity.anonName : nick;
  }

  void _message(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _copy(IdentityService identity) async {
    // Chép npub, không chép link: npub dán được vào "Tin nhắn mới" của Haha
    // và vào mọi app Nostr khác.
    await Clipboard.setData(ClipboardData(text: identity.npub));
    if (mounted) _message(l10n.publicKeyCopied);
  }

  Future<Uint8List> _render(IdentityService identity, String name) {
    return widget.renderPng(
      data: ContactLink.linkFor(identity.publicKeyHex),
      title: '@$name',
      caption: shortQrNpub(identity.npub),
    );
  }

  Future<void> _share(IdentityService identity, QrService qr, String name) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final png = await _render(identity, name);
      await qr.shareImage(
        png,
        fileName: MyQrTab.imageFileName,
        text: l10n.messageMeOnHahaOpenHaha(identity.npub),
      );
    } catch (_) {
      if (mounted) _message(l10n.couldNotOpenTheShareSheet);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(IdentityService identity, QrService qr, String name) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final png = await _render(identity, name);
      final location = await qr.saveImage(png, fileName: MyQrTab.imageFileName);
      if (mounted) _message(l10n.pictureSavedTo(location));
    } on QrPlatformException catch (e) {
      if (!mounted) return;
      _message(
        e.error == QrPlatformError.storage
            ? l10n.notEnoughFreeSpaceToSave
            : l10n.couldNotSaveThePicturePlease,
      );
    } catch (_) {
      if (mounted) _message(l10n.couldNotSaveThePicturePlease);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final identity = s.identity;
    if (!identity.hasIdentity) return const SizedBox.shrink();
    return ValueListenableBuilder<String?>(
      valueListenable: identity.nickname,
      builder: (context, nickname, _) => _content(context, identity, s.qr, nickname),
    );
  }

  Widget _content(BuildContext context, IdentityService identity, QrService qr, String? nickname) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final name = _nameOf(identity, nickname);
    final link = ContactLink.linkFor(identity.publicKeyHex);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Thẻ 300 như Figma; nhỏ lại trên màn hẹp, mã giữ tỉ lệ 232/300.
        final card = (constraints.maxWidth - 2 * AppDimens.pagePadding)
            .clamp(160.0, MyQrTab.cardSize)
            .toDouble();
        final code = card * MyQrTab.codeSize / MyQrTab.cardSize;
        return ListView(
          padding: EdgeInsets.only(top: 21, bottom: MediaQuery.paddingOf(context).bottom + 24),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.scanThisCodeToMessageYou,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(color: p.textSecondary),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                key: const Key('my-qr-card'),
                width: card,
                height: card,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  // Luôn trắng, cả ở chế độ tối: máy quét cần mã đen trên trắng.
                  color: QrColors.light,
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  border: dark ? null : Border.all(color: p.divider),
                ),
                child: QrCodeView(data: link, size: code, semanticLabel: l10n.yourQrCode),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '@$name',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.profileName.copyWith(color: p.textPrimary),
              ),
            ),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Semantics(
                label: l10n.publicKey2(identity.npub),
                excludeSemantics: true,
                child: Text(
                  shortQrNpub(identity.npub),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(color: p.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: 21),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
              // Ba nút trên một hàng như Figma; xuống hàng khi chữ lớn.
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _SoftButton(
                    icon: LucideIcons.copy,
                    label: l10n.copy,
                    onPressed: () => _copy(identity),
                  ),
                  _SoftButton(
                    icon: LucideIcons.share2,
                    label: l10n.share,
                    onPressed: _busy ? null : () => _share(identity, qr, name),
                  ),
                  _SoftButton(
                    icon: LucideIcons.download,
                    label: l10n.savePicture,
                    onPressed: _busy ? null : () => _save(identity, qr, name),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Nút "mềm" của khung 18: nền xanh nhạt (xanh tối ở chế độ tối), biểu tượng
/// và chữ màu xanh, bo tròn. Cao 44 (Figma 42) cho đủ vùng chạm.
class _SoftButton extends StatelessWidget {
  const _SoftButton({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;

  /// Null: nút mờ đi, không bấm được.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: p.iconCircle,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 18, color: AppPalette.of(context).accent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.link.copyWith(
                        color: AppPalette.of(context).accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
