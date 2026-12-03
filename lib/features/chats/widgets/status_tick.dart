import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/message_status.dart';
import '../../../l10n/l10n.dart';

/// Delivery state of an own message: clock = pending, one check = sent,
/// two checks = delivered, red alert = failed. Nothing for incoming messages.
class StatusTick extends StatelessWidget {
  const StatusTick({super.key, required this.status, this.size = 16, this.pendingColor});

  final MessageStatus status;
  final double size;

  /// Color of the clock; defaults to the secondary text color.
  final Color? pendingColor;

  static String? labelFor(MessageStatus status) {
    switch (status.normalized) {
      case MessageStatus.pending:
        return l10n.sending;
      case MessageStatus.sent:
        return l10n.sent;
      case MessageStatus.failed:
        return l10n.sendingFailed;
      case MessageStatus.received:
      case MessageStatus.legacyDelivered:
      case MessageStatus.legacyExpired:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color color;
    // 28/11/2026: no read receipts, so one tick is the last state.
    switch (status.normalized) {
      case MessageStatus.pending:
        icon = LucideIcons600.clock;
        color = pendingColor ?? AppPalette.of(context).textSecondary;
      case MessageStatus.sent:
        icon = LucideIcons600.check;
        color = AppPalette.of(context).accent;
      case MessageStatus.failed:
        icon = LucideIcons600.circleAlert;
        color = AppColors.danger;
      case MessageStatus.received:
      case MessageStatus.legacyDelivered:
      case MessageStatus.legacyExpired:
        return const SizedBox.shrink();
    }
    return Semantics(
      label: labelFor(status),
      child: Icon(icon, size: size, color: color),
    );
  }
}

/// Small filled star marking a favorite chat (Lucide has outline icons only).
class FilledStar extends StatelessWidget {
  const FilledStar({super.key, this.size = 14, this.color = AppColors.star});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: l10n.favorite,
      child: CustomPaint(size: Size.square(size), painter: _StarPainter(color)),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.08;
    final c = Offset(size.width / 2, size.height * 0.53);
    final outer = size.width / 2 - stroke;
    final inner = outer * 0.48;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
    canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.color != color;
}
