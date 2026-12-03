import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/icon_circle.dart';
import '../../../core/widgets/primary_button.dart';

/// Plain onboarding background, safe area and status bar icons that match the
/// theme (dark icons in light mode, light icons on AMOLED black).
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: base.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: p.background,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: p.background,
        // Replaces the Material 3 body style (letter spacing 0.25, line height
        // 1.43) that would leak into AppTextStyles: Figma uses neither.
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(child: child),
        ),
      ),
    );
  }
}

/// Column that fills the available height and scrolls when its content is
/// taller (small phones, large font size). Use [Spacer]s inside it.
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}

/// Layout of the permission screens (05-07, 29, 30): small gray label at the
/// top left, icon circle, title, explanation, optional extra block, then the
/// page dots, the blue button and an optional text link at the bottom.
///
/// Distances follow the 412x906 Figma frames, measured from the safe area.
class PermissionLayout extends StatelessWidget {
  const PermissionLayout({
    super.key,
    required this.label,
    required this.icon,
    this.badge,
    required this.title,
    required this.body,
    this.extra,
    this.extraOffset = 74,
    this.minExtraGap = 0,
    this.dots,
    required this.buttonLabel,
    required this.onButton,
    this.buttonLoading = false,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String label;
  final IconData icon;
  final IconData? badge;
  final String title;
  final String body;

  /// Shown under [body] (explanation card, link, status note).
  final Widget? extra;

  /// Distance from the top of [body] to the top of [extra] (Figma: 74).
  final double extraOffset;

  /// Smallest space between the end of [body] and [extra], for a long body
  /// that would otherwise touch a status note.
  final double minExtraGap;
  final Widget? dots;
  final String buttonLabel;
  final VoidCallback? onButton;
  final bool buttonLoading;

  /// Text link under the button ("Để sau", "Đã xong").
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return FillOrScroll(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Text(label, style: AppTextStyles.stepLabel.copyWith(color: p.textSecondary)),
        ),
        const SizedBox(height: 57),
        Center(
          // IconCircle reserves 8 px on the right for its badge: shift it so
          // the circle itself is centered.
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: badge == null
                ? IconCircle(icon: icon)
                : Stack(
                    children: <Widget>[
                      IconCircle(icon: icon),
                      // Figma puts the badge a little higher than IconCircle does.
                      Positioned(left: 80, top: 78, child: _Badge(icon: badge!)),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.onboardingTitle.copyWith(color: p.textPrimary),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          // 1 px wider than Figma: Flutter measures some lines 0.3 px wider and
          // would wrap them earlier than the design.
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding - 1),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: extra == null ? 0 : extraOffset),
            child: Padding(
              padding: EdgeInsets.only(bottom: extra == null ? 0 : minExtraGap),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: AppTextStyles.onboardingBody.copyWith(color: p.textSecondary),
              ),
            ),
          ),
        ),
        ?extra,
        const Spacer(),
        const SizedBox(height: 16),
        SizedBox(height: 6, child: Center(child: dots)),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
          child: PrimaryButton(label: buttonLabel, onPressed: onButton, loading: buttonLoading),
        ),
        SizedBox(
          height: 60,
          child: secondaryLabel == null
              ? null
              : Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: OnboardingLink(label: secondaryLabel!, onPressed: onSecondary),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Small blue circle with a white border over the icon circle (step 1).
class _Badge extends StatelessWidget {
  const _Badge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppPalette.of(context).accent,
        shape: BoxShape.circle,
        border: Border.all(color: AppPalette.of(context).background, width: 3),
      ),
      child: Icon(icon, size: 20, color: Colors.white),
    );
  }
}

/// Blue text link, 44 px tall tap target ("Để sau", "Xem hướng dẫn...").
class OnboardingLink extends StatelessWidget {
  const OnboardingLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppPalette.of(context).accent,
        textStyle: AppTextStyles.link,
        minimumSize: const Size(88, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// Gray rounded card listing short lines (screens 29 and 30).
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows});

  final List<InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) children.add(const SizedBox(height: 16));
      children.add(rows[i]);
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppPalette.of(context).field,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// One line of [InfoCard]: a 22 px round marker and a text.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.marker, required this.text});

  final Widget marker;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        marker,
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.explanation.copyWith(color: AppPalette.of(context).textPrimary),
          ),
        ),
      ],
    );
  }
}

/// 22 px colored circle with a small white icon or number inside.
class RoundMarker extends StatelessWidget {
  const RoundMarker({super.key, required this.color, this.icon, this.number});

  final Color color;
  final IconData? icon;
  final int? number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: number != null
          ? Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.0,
                color: Colors.white,
              ),
            )
          : Icon(icon, size: 14, color: Colors.white),
    );
  }
}

/// Tinted rounded note under the explanation: green when a permission is
/// granted, red for a problem.
class StatusNote extends StatelessWidget {
  const StatusNote({super.key, required this.text, required this.icon, required this.color});

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: AppTextStyles.explanation.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
