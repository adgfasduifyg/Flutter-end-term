import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// Uppercase gray header above a card ("BIỆT DANH", "GIAO DIỆN").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(34, 22, 34, 8),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.sectionHeader.copyWith(color: AppPalette.of(context).textSecondary),
      ),
    );
  }
}

/// Rounded card (radius 40) holding rows separated by inset dividers.
class GroupedCard extends StatelessWidget {
  const GroupedCard({
    super.key,
    required this.children,
    this.dividerIndent = 56,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  final List<Widget> children;

  /// Left inset of the dividers between rows (matches the icon column).
  final double dividerIndent;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(Divider(height: 1, indent: dividerIndent, color: p.divider));
      rows.add(children[i]);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: Column(children: rows)),
      ),
    );
  }
}

/// A row inside [GroupedCard]: optional leading icon, title, subtitle, trailing.
class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.titleColor,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 24, color: iconColor ?? AppPalette.of(context).accent),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    style: AppTextStyles.rowTitle.copyWith(color: titleColor ?? p.textPrimary)),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary)),
                ],
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(onTap: enabled ? onTap : null, child: content),
    );
  }
}
