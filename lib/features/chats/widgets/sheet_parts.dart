import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/dialog_insets.dart';
import '../../../l10n/l10n.dart';

/// Text of input fields: Inter 16 without the Material 3 body line height
/// (1.5) and letter spacing (0.5) that TextField would otherwise add.
const TextStyle chatInputStyle = TextStyle(
  fontFamily: AppTextStyles.fontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  height: 1.2,
  letterSpacing: 0,
);

/// Background of the chat-list sheets: white in light mode (frame 09) and the
/// sheet gray on AMOLED black.
Color chatSheetColor(BuildContext context) {
  final p = AppPalette.of(context);
  return Theme.of(context).brightness == Brightness.dark ? p.sheet : p.card;
}

/// Opens a rounded bottom sheet in the style of frame 09. A sheet taller than
/// the screen (landscape, large font size) stays under the status bar; its
/// content should scroll.
Future<T?> showChatSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: chatSheetColor(context),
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

/// Handle color of the white sheet in frame 09 (light mode).
const Color _lightSheetHandle = Color(0xFFC7C7CC);

/// The small gray bar at the top of a sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: dark ? AppPalette.of(context).handle : _lightSheetHandle,
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }
}

/// Sheet row: colored circle with a white icon, title and subtitle (frame 09).
/// A disabled row is dimmed and shows "Sắp có".
class SheetEntry extends StatelessWidget {
  const SheetEntry({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  /// Null shows the row disabled with the "Sắp có" label.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final enabled = onTap != null;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: <Widget>[
          Container(
            width: AppDimens.rowAvatar,
            height: AppDimens.rowAvatar,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, size: 22, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          if (!enabled) ...<Widget>[const SizedBox(width: 10), const SoonLabel()],
        ],
      ),
    );
    if (!enabled) {
      return Semantics(
        enabled: false,
        label: l10n.comingSoon2(title),
        excludeSemantics: true,
        child: Opacity(opacity: 0.45, child: row),
      );
    }
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// Small "Sắp có" pill for features that are not in this version.
class SoonLabel extends StatelessWidget {
  const SoonLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.divider,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Text(
        l10n.comingSoon,
        style: AppTextStyles.rowSubtitle.copyWith(
          color: p.textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          height: 16 / 12,
        ),
      ),
    );
  }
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

/// Asks before a destructive action. Returns true when confirmed.
Future<bool> confirmChatAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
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
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
