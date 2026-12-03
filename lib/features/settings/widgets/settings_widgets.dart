import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';

// SegmentedPill moved to core/widgets (module 3: the QR page uses it too).
export '../../../core/widgets/segmented_pill.dart';

/// Gray chevron color of the Figma rows (light #C7C7CC, dark #48484A).
Color chevronColor(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF48484A)
    : const Color(0xFFC7C7CC);

/// Resets the text style that the card's `Material` puts around its rows
/// (Material 3 body style: line height 1.43, letter spacing 0.25), which would
/// make rows taller and wrap text earlier than in Figma.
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

/// Row of the about and settings cards (frames 20-23): leading icon, title,
/// optional subtitle and trailing widget. The cards of these frames have no
/// dividers, so rows are stacked in one column inside a `GroupedCard`.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.titleBadge,
    this.titleColor,
    this.onTap,
    this.verticalPadding = 11,
    this.alignTop = false,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;

  /// 24x24 slot: an icon, a status dot or the small logo.
  final Widget? leading;
  final Widget? trailing;

  /// Small label after the title (e.g. "Sắp có").
  final Widget? titleBadge;
  final Color? titleColor;
  final VoidCallback? onTap;

  /// 11 in the settings and "Về Haha" rows, 13 in the "Cách dùng" rows.
  final double verticalPadding;

  /// "Về Haha" rows put the icon next to the title instead of centering it.
  final bool alignTop;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // A disabled row is dimmed, except its badge which stays readable.
    Widget dim(Widget child) => enabled ? child : Opacity(opacity: 0.45, child: child);
    final titleText = dim(
      Text(title, style: AppTextStyles.rowTitle.copyWith(color: titleColor ?? p.textPrimary)),
    );
    final content = Padding(
      // 16 px on the right instead of 18: Flutter measures some lines a
      // little wider than Figma and would wrap them earlier.
      padding: EdgeInsets.fromLTRB(18, verticalPadding, 16, verticalPadding),
      child: Row(
        crossAxisAlignment: alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: <Widget>[
          if (leading != null) ...<Widget>[
            dim(SizedBox(width: 24, height: 24, child: Center(child: leading))),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (titleBadge == null)
                  titleText
                else
                  Row(
                    children: <Widget>[
                      Flexible(child: titleText),
                      const SizedBox(width: 8),
                      titleBadge!,
                    ],
                  ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  dim(
                    Text(
                      subtitle!,
                      style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 12),
            dim(trailing!),
            const SizedBox(width: 2),
          ],
        ],
      ),
    );
    return PlainTextStyle(
      child: Semantics(
        enabled: enabled,
        child: InkWell(onTap: enabled ? onTap : null, child: content),
      ),
    );
  }
}

/// Blue line icon of a row (24 px, Lucide stroke 2).
class RowIcon extends StatelessWidget {
  const RowIcon(this.icon, {super.key, this.color});

  final IconData icon;

  /// Default: the theme colour.
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(icon, size: 24, color: color ?? AppPalette.of(context).accent);
}

/// 10 px colored dot of the connection status row.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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

/// iOS-style toggle of the Figma rows (51x31 track, white knob).
class SettingsToggle extends StatelessWidget {
  const SettingsToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // CupertinoSwitch reserves 4 px around its track; keep only the track in
    // the layout so the row padding matches Figma. The whole row is tappable.
    return SizedBox(
      width: 51,
      height: 31,
      child: OverflowBox(
        minWidth: 59,
        maxWidth: 59,
        minHeight: 39,
        maxHeight: 39,
        child: CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppPalette.of(context).accent,
          inactiveTrackColor: p.divider,
          thumbColor: Colors.white,
        ),
      ),
    );
  }
}

/// "Mã nguồn mở · Riêng tư · Phi tập trung" at the bottom of both tabs.
class SettingsFooter extends StatelessWidget {
  const SettingsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      l10n.openSourcePrivateDecentralized,
      textAlign: TextAlign.center,
      style: AppTextStyles.listTime.copyWith(color: AppPalette.of(context).textSecondary),
    );
  }
}
