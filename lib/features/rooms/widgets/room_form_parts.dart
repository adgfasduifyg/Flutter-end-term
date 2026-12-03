import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';

/// Text of the fields on the grouped screens (Inter 16, no Material line
/// height or letter spacing).
const TextStyle roomFieldStyle = TextStyle(
  fontFamily: AppTextStyles.fontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  height: 1.2,
  letterSpacing: 0,
);

/// Scaffold of the grouped screens 10-13 and 24, 25, 27: gray background,
/// back chevron and title, scrolling [children], [button] pinned at the
/// bottom (it scrolls with the rest when the window is short).
class RoomFormScaffold extends StatelessWidget {
  const RoomFormScaffold({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.action,
    this.button,
  });

  final String title;
  final String? subtitle;

  /// Icon button at the right of the bar (share on 12 and 25).
  final Widget? action;
  final List<Widget> children;
  final Widget? button;

  /// Below this height the button scrolls with the fields.
  static const double _minHeightForPinnedButton = 240;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.groupedBackground,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.groupedBackground,
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final pinned = constraints.maxHeight >= _minHeightForPinnedButton;
                final bottom = button == null
                    ? null
                    : Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 30), child: button);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    RoomTopBar(title: title, subtitle: subtitle, action: action),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 16),
                        children: <Widget>[...children, if (!pinned) ?bottom],
                      ),
                    ),
                    if (pinned) ?bottom,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Back chevron, title (and a small subtitle under it) on the grouped
/// background.
class RoomTopBar extends StatelessWidget {
  const RoomTopBar({super.key, required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2, right: 4),
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: l10n.back,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(LucideIcons.chevronLeft, size: 28, color: AppPalette.of(context).accent),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rowSubtitle.copyWith(
                        color: p.textSecondary,
                        height: 1.2,
                      ),
                    ),
                ],
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// Uppercase gray title above a field or card ("TÊN NHÓM").
class RoomSectionTitle extends StatelessWidget {
  const RoomSectionTitle(this.text, {super.key, this.top = 28});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(34, top, 34, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 16),
        child: Text(
          text.toUpperCase(),
          style: AppTextStyles.sectionHeader.copyWith(
            color: AppPalette.of(context).textSecondary,
            letterSpacing: 0.52,
          ),
        ),
      ),
    );
  }
}

/// Gray helper text under a field; red when it is an error.
class RoomHint extends StatelessWidget {
  const RoomHint({super.key, required this.text, this.isError = false, this.bottom = 12});

  final String text;
  final bool isError;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(34, 10, 34, bottom),
      child: Text(
        text,
        style: AppTextStyles.rowSubtitle.copyWith(
          color: isError ? AppColors.danger : p.textSecondary,
        ),
      ),
    );
  }
}

/// White pill text field (radius 40), with an optional trailing button.
class RoomTextField extends StatelessWidget {
  const RoomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.fieldKey,
    this.maxLength,
    this.maxLines = 1,
    this.hasError = false,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.monospace = false,
    this.noSpaces = false,
    this.capitalization = TextCapitalization.sentences,
  });

  final TextEditingController controller;
  final String hintText;
  final Key? fieldKey;
  final int? maxLength;
  final int maxLines;
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;

  /// Keys and codes: medium weight, no autocorrect.
  final bool monospace;

  /// Spaces are dropped as they are typed or pasted (npub).
  final bool noSpaces;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(maxLines > 1 ? 28 : AppDimens.radius),
          border: hasError ? Border.all(color: AppColors.danger, width: 1.5) : null,
        ),
        padding: EdgeInsets.only(left: 22, right: trailing == null ? 22 : 5),
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                key: fieldKey,
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                minLines: 1,
                maxLines: maxLines,
                autocorrect: !monospace,
                enableSuggestions: !monospace,
                textCapitalization: monospace ? TextCapitalization.none : capitalization,
                keyboardType: monospace
                    ? TextInputType.visiblePassword
                    : (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
                textInputAction: maxLines > 1 ? TextInputAction.newline : TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  if (noSpaces) FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
                ],
                style: roomFieldStyle.copyWith(
                  color: p.textPrimary,
                  fontWeight: monospace ? FontWeight.w600 : FontWeight.w400,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: hintText,
                  hintStyle: roomFieldStyle.copyWith(color: p.textSecondary),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Small round icon button inside a field (paste, clear, scan).
class FieldIconButton extends StatelessWidget {
  const FieldIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      onPressed: onPressed,
      icon: Icon(icon, size: 20, color: color ?? AppPalette.of(context).textSecondary),
    );
  }
}

/// White rounded card on the grouped background.
class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Material(
        color: AppPalette.of(context).card,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// "✓ text" line of the "VỀ KÊNH CÔNG KHAI" card (frame 24).
class CheckLine extends StatelessWidget {
  const CheckLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: AppPalette.of(context).accent, shape: BoxShape.circle),
            child: const Icon(LucideIcons.check, size: 14, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: AppTextStyles.explanation.copyWith(color: p.textPrimary)),
          ),
        ],
      ),
    );
  }
}

/// Readable text for an error thrown by the room service: its Vietnamese
/// message, else [fallback].
String roomErrorText(Object error, {required String fallback}) {
  String? message;
  if (error is ArgumentError) {
    message = error.message?.toString();
  } else if (error is StateError) {
    message = error.message;
  } else if (error is FormatException) {
    message = error.message;
  }
  if (message == null || message.trim().isEmpty) return fallback;
  if (!RegExp(r'[^\x00-\x7F]').hasMatch(message)) return fallback;
  return message.trim();
}
