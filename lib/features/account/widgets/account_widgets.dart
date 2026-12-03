import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';

/// Gray chevron color of the Figma rows (light #C7C7CC, dark #48484A).
Color chevronColor(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF48484A)
    : const Color(0xFFC7C7CC);

/// Resets the text style that a card's `Material` puts around its rows
/// (Material 3 body style: line height 1.43, letter spacing 0.25), which
/// would make text wider and rows taller than in Figma.
class PlainTextStyle extends StatelessWidget {
  const PlainTextStyle({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 14,
        color: AppPalette.of(context).textPrimary,
      ),
      child: child,
    );
  }
}

/// Blue icon button with a 44x44 tap area (back, edit, copy).
class AccountIconButton extends StatelessWidget {
  const AccountIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 22,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      icon: Icon(icon, size: size, color: AppPalette.of(context).accent),
    );
  }
}

/// Top bar of frame 17: back chevron and "Tài khoản" (46 px under the
/// status bar, same gray as the page).
class AccountTopBar extends StatelessWidget {
  const AccountTopBar({super.key, required this.title, required this.onBack, required this.icon});

  final String title;
  final VoidCallback onBack;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      height: 46,
      color: p.groupedBackground,
      child: Row(
        children: <Widget>[
          AccountIconButton(icon: icon, size: 28, tooltip: l10n.back, onPressed: onBack),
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

/// One-line value in a card with a blue action icon at the right
/// (nickname with the pen, npub with the copy icon). The whole row is
/// tappable as well.
class AccountFieldRow extends StatelessWidget {
  const AccountFieldRow({
    super.key,
    required this.value,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final String value;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return PlainTextStyle(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Row(
            children: <Widget>[
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldValue.copyWith(color: p.textPrimary),
                ),
              ),
              const SizedBox(width: 3),
              AccountIconButton(icon: icon, tooltip: tooltip, onPressed: onTap),
              const SizedBox(width: 7),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gray explanation under a card ("Biệt danh hiển thị với người khác...").
class AccountHint extends StatelessWidget {
  const AccountHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 10, 36, 0),
      child: Text(
        text,
        style: AppTextStyles.rowSubtitle.copyWith(color: AppPalette.of(context).textSecondary),
      ),
    );
  }
}

/// Small "Sắp có" pill for features that are not in this version.
class SoonLabel extends StatelessWidget {
  const SoonLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppPalette.of(context).accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Text(
        l10n.comingSoon,
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 15 / 12,
          color: AppPalette.of(context).accent,
        ),
      ),
    );
  }
}
