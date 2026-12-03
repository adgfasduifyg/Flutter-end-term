import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/dialog_insets.dart';
import '../../../domain/file_models.dart';
import '../../../domain/message_status.dart';
import '../../../l10n/l10n.dart';

/// Star color of the conversation header in Figma.
const Color favoriteStarColor = Color(0xFFFFB800);

/// Green pill background of "Đã xác minh" on AMOLED black (frame 16 dark).
const Color verifiedSurfaceDark = Color(0xFF0F2E1A);

/// Text of input fields: Inter 16 without the Material 3 body line height
/// (1.5) and letter spacing (0.5) that TextField would otherwise add.
const TextStyle inputTextStyle = TextStyle(
  fontFamily: AppTextStyles.fontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  height: 1.2,
  letterSpacing: 0,
);

/// Delivery state of an own message: clock = pending, one check = sent,
/// two checks = delivered, red alert = failed. Nothing for incoming messages.
class MessageTick extends StatelessWidget {
  const MessageTick({super.key, required this.status, this.size = 14, required this.pendingColor});

  final MessageStatus status;
  final double size;
  final Color pendingColor;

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
        color = pendingColor;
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
    return Icon(icon, size: size, color: color, semanticLabel: labelFor(status));
  }
}

/// Small centered pill on the chat background: the end-to-end notice and the
/// day separators ("Hôm nay").
class ChatPill extends StatelessWidget {
  const ChatPill({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Center(
      child: Container(
        // A minimum height: the pill grows with a large font size.
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          color: p.bubbleIn,
          borderRadius: BorderRadius.circular(AppDimens.radius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 14, color: p.textSecondary),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.listTime.copyWith(
                  color: p.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filled star (Lucide has outline icons only).
class FilledStar extends StatelessWidget {
  const FilledStar({super.key, this.size = 22, this.color = favoriteStarColor});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _StarPainter(color));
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

/// The small gray bar at the top of a sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: AppPalette.of(context).handle,
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }
}

/// Opens a rounded bottom sheet on the sheet background. A sheet taller than
/// the screen (landscape, large font size) stays under the status bar; its
/// content should scroll.
Future<T?> showRoundedSheet<T>(BuildContext context, WidgetBuilder builder, {Color? color}) {
  final p = AppPalette.of(context);
  final dark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: color ?? (dark ? p.sheet : p.card),
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radius)),
    ),
    builder: (context) => DefaultTextStyle(
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 14,
        color: AppPalette.of(context).textPrimary,
      ),
      child: builder(context),
    ),
  );
}

/// Plain action row of a small sheet (icon + label).
class SheetActionRow extends StatelessWidget {
  const SheetActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = destructive ? AppColors.danger : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 24, color: color ?? AppPalette.of(context).accent),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.rowTitle.copyWith(color: color ?? p.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks before an action. Returns true when confirmed.
Future<bool> confirmContactAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      // Scrolls in a short window (keyboard open in landscape, large font).
      scrollable: true,
      insetPadding: dialogInsetPadding(context),
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
        TextButton(
          style: destructive ? TextButton.styleFrom(foregroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Readable text for an error thrown by a service. Services throw Vietnamese
/// messages meant for the user ("Tin nhắn quá dài"); anything else (English
/// technical text, no message) shows [fallback].
String serviceErrorText(Object error, {required String fallback}) {
  String? message;
  if (error is FileTransferException) {
    // Module 2: always a Vietnamese message meant for the user.
    message = error.message;
  } else if (error is ArgumentError) {
    message = error.message?.toString();
  } else if (error is StateError) {
    message = error.message;
  } else if (error is FormatException) {
    message = error.message;
  } else if (error is Exception) {
    final s = error.toString();
    message = s.startsWith('Exception: ') ? s.substring(11) : null;
  }
  if (message == null || message.trim().isEmpty) return fallback;
  // Vietnamese text always has letters outside ASCII.
  if (!RegExp(r'[^\x00-\x7F]').hasMatch(message)) return fallback;
  return message.trim();
}
