import 'package:flutter/material.dart';

import '../../../core/widgets/haha_logo.dart';
import '../../../domain/app_icon.dart';
import 'app_icon_art.dart';

/// Module 9: biểu tượng [icon] như trên màn hình chính (mặt nạ tròn của
/// launcher), vẽ từ cùng hình học với biểu tượng Android
/// (`tool/generate_app_icons.py`).
class AppIconPreview extends StatelessWidget {
  const AppIconPreview({super.key, required this.icon, this.size = 48});

  final AppIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (icon == AppIcon.haha) return HahaLogo(size: size);
    return SizedBox.square(
      dimension: size,
      child: ClipOval(child: CustomPaint(painter: _AppIconPainter(icon))),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter(this.icon);

  final AppIcon icon;

  @override
  void paint(Canvas canvas, Size size) {
    final (top, bottom) = appIconBackground(icon);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, bottom],
        ).createShader(rect),
    );
    // Phần nhìn thấy của adaptive icon là 18..90 trong khung 108.
    canvas
      ..save()
      ..scale(size.width / 72, size.height / 72)
      ..translate(-18, -18);
    paintAppIconArt(canvas, icon);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AppIconPainter oldDelegate) => oldDelegate.icon != icon;
}
