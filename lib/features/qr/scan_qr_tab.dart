import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/qr_models.dart';
import 'qr_link_handler.dart';
import '../../l10n/l10n.dart';

/// Module 3, khung 19 "Quét mã": khung camera bo góc với bốn góc ngắm và
/// vạch quét màu xanh, hàng "Chọn ảnh mã QR từ thư viện" và câu ghi chú.
///
/// - Quyền camera chỉ được hỏi ở đây, lần đầu mở thẻ này trong màn hình
///   ([askOnOpen]). Từ chối thì khung camera hiện nút "Cho phép camera";
///   chặn hẳn thì nút "Mở cài đặt". Quay lại từ Cài đặt thì tự kiểm tra lại.
/// - Đọc được mã: [onScanned] khi màn hình chỉ cần nội dung (chế độ trả kết
///   quả), nếu không thì [openScannedText] (bảng "Kết nối" cho mã của một
///   người, một dòng báo cho mã khác).
/// - Camera chỉ chạy khi thẻ này đang hiện; đổi sang "Mã của tôi" là tắt.
class ScanQrTab extends StatefulWidget {
  const ScanQrTab({
    super.key,
    this.askOnOpen = true,
    this.onAsked,
    this.onScanned,
    this.showFootnote = true,
  });

  /// Hỏi quyền camera ngay khi mở thẻ (nếu chưa có quyền).
  final bool askOnOpen;

  /// Gọi khi đã hỏi quyền một lần, để màn hình không hỏi lại mỗi lần đổi thẻ.
  final VoidCallback? onAsked;

  /// Không null: nhận nội dung mã đầu tiên đọc được thay cho [openScannedText].
  final ValueChanged<String>? onScanned;

  /// Câu "Mã QR chỉ chứa khoá công khai của bạn..." ở cuối.
  final bool showFootnote;

  /// Khung camera của Figma: rộng 380, cao 470.
  static const double cameraWidth = 380;
  static const double cameraHeight = 470;

  @override
  State<ScanQrTab> createState() => _ScanQrTabState();
}

/// Trạng thái của khung camera.
enum _CameraState { checking, live, denied, blocked }

class _ScanQrTabState extends State<ScanQrTab> with WidgetsBindingObserver {
  _CameraState _camera = _CameraState.checking;
  bool _checking = false;

  /// Đang xử lý một mã (bảng "Kết nối" đang mở): bỏ qua mã đọc thêm.
  bool _handling = false;

  /// Đang đọc ảnh từ thư viện.
  bool _readingImage = false;

  /// Mã vừa xử lý xong và lúc xong, để camera đọc lại cùng mã đó không báo
  /// hay mở bảng liên tục.
  String? _lastHandled;
  DateTime? _lastHandledAt;
  static const Duration _repeatDelay = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCamera(ask: widget.askOnOpen));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Người dùng có thể vừa bật quyền camera trong Cài đặt.
    if (state == AppLifecycleState.resumed && _camera != _CameraState.live) {
      _checkCamera(ask: false);
    }
  }

  Future<void> _checkCamera({required bool ask}) async {
    if (_checking || !mounted) return;
    _checking = true;
    try {
      final qr = AppScope.of(context).qr;
      var access = await qr.cameraAccess();
      if (access != CameraAccess.granted && ask) {
        widget.onAsked?.call();
        access = await qr.requestCameraAccess();
      }
      if (mounted) setState(() => _camera = _stateOf(access));
    } finally {
      _checking = false;
    }
  }

  Future<void> _allowCamera() async {
    if (_checking) return;
    _checking = true;
    try {
      final access = await AppScope.of(context).qr.requestCameraAccess();
      widget.onAsked?.call();
      if (mounted) setState(() => _camera = _stateOf(access));
    } finally {
      _checking = false;
    }
  }

  static _CameraState _stateOf(CameraAccess access) {
    switch (access) {
      case CameraAccess.granted:
        return _CameraState.live;
      case CameraAccess.denied:
        return _CameraState.denied;
      case CameraAccess.permanentlyDenied:
        return _CameraState.blocked;
    }
  }

  Future<void> _onText(String raw, {required bool fromCamera}) async {
    if (_handling || !mounted) return;
    final onScanned = widget.onScanned;
    if (onScanned != null) {
      _handling = true;
      onScanned(raw);
      return;
    }
    // Mã vẫn nằm trước camera sau khi vừa báo, hoặc sau khi người dùng bấm
    // "Huỷ": chờ một lúc rồi mới xử lý lại, không mở bảng liên tục.
    if (fromCamera && raw == _lastHandled) {
      final last = _lastHandledAt;
      if (last != null && DateTime.now().difference(last) < _repeatDelay) return;
    }
    _handling = true;
    try {
      await openScannedText(context, raw);
    } finally {
      // Đã sang đoạn chat thì màn hình này không còn nữa.
      if (mounted) {
        _handling = false;
        _lastHandled = raw;
        _lastHandledAt = DateTime.now();
      }
    }
  }

  Future<void> _pickImage() async {
    if (_readingImage || _handling) return;
    setState(() => _readingImage = true);
    List<String>? texts;
    var failed = false;
    try {
      texts = await AppScope.of(context).qr.scanImageFromGallery();
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() => _readingImage = false);
    if (failed) {
      showScanMessage(context, l10n.cannotReadThisPictureChooseAnother);
      return;
    }
    if (texts == null) return; // Người dùng không chọn ảnh.
    if (texts.isEmpty) {
      showScanMessage(context, l10n.noQrCodeFoundInThis);
      return;
    }
    // Ảnh có nhiều mã: ưu tiên mã của một người.
    final s = AppScope.of(context);
    final me = s.identity.hasIdentity ? s.identity.publicKeyHex : null;
    final best = texts.firstWhere(
      (t) => classifyScannedText(t, myPublicKey: me) is ScannedContact,
      orElse: () => texts!.first,
    );
    await _onText(best, fromCamera: false);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 2 * AppDimens.pagePadding).clamp(
          0.0,
          double.infinity,
        );
        // Tỉ lệ 380 x 470 của Figma, không cao quá 470 (màn ngang, máy tính bảng).
        final height = (width * ScanQrTab.cameraHeight / ScanQrTab.cameraWidth)
            .clamp(260.0, ScanQrTab.cameraHeight)
            .toDouble();
        return ListView(
          padding: EdgeInsets.only(top: 21, bottom: MediaQuery.paddingOf(context).bottom + 24),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
              child: SizedBox(height: height, child: _cameraBox(context)),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
              child: _GalleryRow(busy: _readingImage, onTap: _pickImage),
            ),
            if (widget.showFootnote) ...<Widget>[
              const SizedBox(height: 28),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 270),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      l10n.theQrCodeOnlyHoldsYour,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _cameraBox(BuildContext context) {
    final qr = AppScope.of(context).qr;
    final Widget content;
    switch (_camera) {
      case _CameraState.checking:
        content = const _ScanOverlay(animate: false);
      case _CameraState.live:
        content = Stack(
          fit: StackFit.expand,
          children: <Widget>[
            qr.buildCamera(
              onDetect: (raw) => _onText(raw, fromCamera: true),
              errorBuilder: (_) =>
                  _CameraMessage(icon: LucideIcons.cameraOff, text: l10n.cannotOpenTheCameraYouCan),
            ),
            const IgnorePointer(child: _ScanOverlay(animate: true)),
          ],
        );
      case _CameraState.denied:
        content = _CameraMessage(
          icon: LucideIcons.camera,
          text: l10n.hahaNeedsTheCameraToScan,
          action: l10n.allowCamera,
          onAction: _allowCamera,
        );
      case _CameraState.blocked:
        content = _CameraMessage(
          icon: LucideIcons.cameraOff,
          text: l10n.theCameraPermissionIsOffTurn,
          action: l10n.openSettings,
          onAction: () => AppScope.of(context).permissions.openAppSettings(),
        );
    }
    return ClipRRect(
      key: const Key('qr-camera-box'),
      borderRadius: BorderRadius.circular(AppDimens.radius),
      child: DecoratedBox(
        // Nền tối của Figma, thấy được khi camera chưa chạy.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF3A4752), Color(0xFF1B1F23)],
          ),
        ),
        child: content,
      ),
    );
  }
}

/// Bốn góc ngắm, vạch quét và câu "Đưa mã QR của người kia vào khung",
/// vẽ trên khung camera. Vạch quét chạy lên xuống trong khung ngắm (đứng yên
/// khi máy bật "Giảm chuyển động").
class _ScanOverlay extends StatefulWidget {
  const _ScanOverlay({required this.animate});

  final bool animate;

  @override
  State<_ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<_ScanOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
    value: 0.46,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(_ScanOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.animate && !reduce) {
      if (!_line.isAnimating) _line.repeat(reverse: true);
    } else {
      _line
        ..stop()
        ..value = 0.46;
    }
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final w = constraints.maxWidth;
        // Khung ngắm 240 cách mép trên 90 (Figma), nhỏ lại khi khung camera nhỏ.
        final frame = (w - 140).clamp(140.0, 240.0).clamp(0.0, h * 0.55).toDouble();
        final top = (h * 90 / ScanQrTab.cameraHeight).clamp(16.0, 90.0).toDouble();
        final lineWidth = frame * 200 / 240;
        return Stack(
          children: <Widget>[
            Positioned(
              left: (w - frame) / 2,
              top: top,
              width: frame,
              height: frame,
              child: CustomPaint(
                painter: _CornersPainter(),
                child: AnimatedBuilder(
                  animation: _line,
                  builder: (context, _) {
                    final y = frame * 0.12 + _line.value * frame * 0.76;
                    return Stack(
                      children: <Widget>[
                        Positioned(
                          left: (frame - lineWidth) / 2,
                          top: y - 1.5,
                          width: lineWidth,
                          height: 3,
                          child: DecoratedBox(
                            key: const Key('qr-scan-line'),
                            decoration: BoxDecoration(
                              color: AppPalette.of(context).accent,
                              borderRadius: BorderRadius.circular(1.5),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppPalette.of(context).accent.withValues(alpha: 0.55),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: (h * 52 / ScanQrTab.cameraHeight).clamp(16.0, 52.0).toDouble(),
              child: Text(
                l10n.putTheOtherPersonSQr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  // Đọc được cả khi camera đang thấy một nền sáng.
                  shadows: <Shadow>[Shadow(color: Color(0x99000000), blurRadius: 6)],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Bốn góc bo tròn màu trắng của khung ngắm (icon "scan" của Figma).
class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final s = size.shortestSide;
    final arm = s * 0.17; // chiều dài mỗi cạnh của một góc
    final r = s * 0.075; // bán kính bo góc
    final inset = paint.strokeWidth / 2;
    final l = inset;
    final t = inset;
    final rt = size.width - inset;
    final b = size.height - inset;
    final path = Path()
      // Trên trái
      ..moveTo(l, t + arm)
      ..lineTo(l, t + r)
      ..arcToPoint(Offset(l + r, t), radius: Radius.circular(r))
      ..lineTo(l + arm, t)
      // Trên phải
      ..moveTo(rt - arm, t)
      ..lineTo(rt - r, t)
      ..arcToPoint(Offset(rt, t + r), radius: Radius.circular(r))
      ..lineTo(rt, t + arm)
      // Dưới phải
      ..moveTo(rt, b - arm)
      ..lineTo(rt, b - r)
      ..arcToPoint(Offset(rt - r, b), radius: Radius.circular(r))
      ..lineTo(rt - arm, b)
      // Dưới trái
      ..moveTo(l + arm, b)
      ..lineTo(l + r, b)
      ..arcToPoint(Offset(l, b - r), radius: Radius.circular(r))
      ..lineTo(l, b - arm);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}

/// Thay khung camera khi chưa có quyền hoặc camera lỗi: biểu tượng, câu giải
/// thích và một nút (nếu có).
class _CameraMessage extends StatelessWidget {
  const _CameraMessage({required this.icon, required this.text, this.action, this.onAction});

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 40, color: Colors.white.withValues(alpha: 0.9)),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.explanation.copyWith(color: Colors.white),
            ),
            if (action != null) ...<Widget>[
              const SizedBox(height: 20),
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child: Text(action!, style: AppTextStyles.button),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hàng "Chọn ảnh mã QR từ thư viện" (thẻ xám, cao 62).
class _GalleryRow extends StatelessWidget {
  const _GalleryRow({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: p.field,
      borderRadius: BorderRadius.circular(AppDimens.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('qr-gallery-row'),
        onTap: busy ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 62),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
            child: Row(
              children: <Widget>[
                Icon(LucideIcons.image, size: 24, color: AppPalette.of(context).accent),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l10n.pickAQrCodePictureFrom,
                    style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                  ),
                ),
                const SizedBox(width: 8),
                if (busy)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                else
                  Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: dark ? const Color(0xFF48484A) : const Color(0xFFC7C7CC),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
