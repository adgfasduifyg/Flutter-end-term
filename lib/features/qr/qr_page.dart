import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/segmented_pill.dart';
import 'my_qr_tab.dart';
import 'scan_qr_tab.dart';
import '../../l10n/l10n.dart';

/// Module 3, khung 18-19 "Mã QR của tôi": thanh chọn "Mã của tôi" /
/// "Quét mã" và hai thẻ [MyQrTab], [ScanQrTab].
class QrPage extends StatefulWidget {
  const QrPage({super.key, this.args = const QrPageArgs(), this.renderPng});

  final QrPageArgs args;

  /// Thay hàm vẽ ảnh PNG (kiểm thử).
  @visibleForTesting
  final QrPngRenderer? renderPng;

  @override
  State<QrPage> createState() => _QrPageState();
}

class _QrPageState extends State<QrPage> {
  static List<String> get _tabs => <String>[l10n.myCode, l10n.scanCode];

  late int _tab = widget.args.returnResult || widget.args.tab == QrPageArgs.scanTab
      ? QrPageArgs.scanTab
      : QrPageArgs.myCodeTab;

  /// Đã hỏi quyền camera trong lần mở màn này: đổi thẻ qua lại không hỏi lại.
  bool _cameraAsked = false;

  bool _returned = false;

  void _returnResult(String raw) {
    if (_returned) return;
    _returned = true;
    Navigator.of(context).pop<String>(raw);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    final returnResult = widget.args.returnResult;
    final render = widget.renderPng;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: base.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: p.background,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: p.background,
        // Bỏ kiểu chữ thân bài của Material 3 (giãn chữ, chiều cao dòng) để
        // chữ đúng như Figma.
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _TopBar(title: returnResult ? l10n.scanQrCode : l10n.myQrCode),
                if (!returnResult)
                  Padding(
                    // Figma: thanh chọn cách thanh trên 22, cao 43. Vùng chạm
                    // rộng thêm 4 phía trên để đủ 44.
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: SegmentedPill(
                      labels: _tabs,
                      selected: _tab,
                      trackColor: p.field,
                      hitPadding: const EdgeInsets.only(top: 4),
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                  ),
                Expanded(
                  child: _tab == QrPageArgs.myCodeTab
                      ? (render == null ? const MyQrTab() : MyQrTab(renderPng: render))
                      : ScanQrTab(
                          askOnOpen: !_cameraAsked,
                          onAsked: () => _cameraAsked = true,
                          onScanned: returnResult ? _returnResult : null,
                          showFootnote: !returnResult,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Thanh trên: nút quay lại và tiêu đề (cao 46 dưới thanh trạng thái).
class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SizedBox(
      height: 46,
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: l10n.back,
            onPressed: () => Navigator.maybePop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            icon: Icon(LucideIcons.chevronLeft, size: 28, color: AppPalette.of(context).accent),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}
