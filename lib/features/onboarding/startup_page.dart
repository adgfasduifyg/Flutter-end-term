import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';

import '../../app/app_actions.dart';
import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/haha_logo.dart';
import '../../core/widgets/icon_circle.dart';
import '../../core/widgets/primary_button.dart';
import 'widgets/onboarding_layout.dart';
import '../../l10n/l10n.dart';

/// Screens 01-04: four swipeable intro slides shown until onboarding is done.
///
/// The logo on slide 1 is the hidden panic wipe (3 taps). The button opens the
/// permission steps from any slide. System back goes to the previous slide.
class StartupPage extends StatefulWidget {
  const StartupPage({super.key, this.initialSlide = 0});

  /// Slide shown first (0-3). Used by tests and screenshots.
  final int initialSlide;

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  static List<_Slide> get _slides => <_Slide>[
    _Slide(title: 'Haha', text: l10n.privateAnonymousMessagingNoSignUp),
    _Slide(
      title: l10n.fast,
      text: l10n.messagesArriveInstantlyThroughTheWorldwide,
      icon: LucideIcons200.zap,
      badge: l10n.n1Second,
    ),
    _Slide(
      title: l10n.free,
      text: l10n.noAdsNoFeesHahaIs,
      icon: LucideIcons200.gift,
      badge: l10n.n0,
    ),
    _Slide(
      title: l10n.secure,
      text: l10n.noPhoneNumberNoEmailOnly,
      icon: LucideIcons200.shieldCheck,
      badge: 'E2E',
    ),
  ];

  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialSlide.clamp(0, _slides.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleTheme(bool dark) {
    unawaited(AppScope.of(context).settings.setThemeMode(dark ? ThemeMode.light : ThemeMode.dark));
  }

  void _previousSlide() {
    _controller.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _previousSlide();
      },
      child: OnboardingScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => _toggleTheme(dark),
                  tooltip: dark ? l10n.switchToLightTheme : l10n.switchToDarkTheme,
                  icon: Icon(dark ? LucideIcons.sun : LucideIcons.moon, size: 24),
                  color: p.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _SlideView(slide: _slides[i], first: i == 0),
              ),
            ),
            Center(
              child: PageDots(count: _slides.length, index: _index),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
              child: PrimaryButton(
                label: l10n.startMessaging,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.permissions),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({required this.title, required this.text, this.icon, this.badge});

  final String title;
  final String text;

  /// Null on slide 1, which shows the Haha logo instead.
  final IconData? icon;
  final String? badge;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.first});

  final _Slide slide;
  final bool first;

  /// Panic wipe before onboarding (repeats a wipe that failed). No
  /// confirmation and no message here: there is no identity yet.
  Future<void> _wipe(BuildContext context) async {
    try {
      await AppActions.panicWipe(context, confirm: false);
    } catch (_) {
      // Nothing to show.
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final hero = first
        ? HahaLogo(size: AppDimens.logoHero, onTripleTap: () => unawaited(_wipe(context)))
        : _Hero(icon: slide.icon!, badge: slide.badge!);
    return FillOrScroll(
      children: <Widget>[
        const Spacer(flex: 140),
        Center(child: hero),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
          child: Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.brandTitle.copyWith(color: p.textPrimary),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
          child: Text(
            slide.text,
            textAlign: TextAlign.center,
            style: AppTextStyles.onboardingBody.copyWith(color: p.textSecondary),
          ),
        ),
        const Spacer(flex: 242),
      ],
    );
  }
}

/// Blue gradient circle (same as the logo) with a white line icon and a small
/// white pill at the bottom right ("< 1 giây").
class _Hero extends StatelessWidget {
  const _Hero({required this.icon, required this.badge});

  final IconData icon;
  final String badge;

  @override
  Widget build(BuildContext context) {
    const size = AppDimens.logoHero;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[AppColors.logoGradientTop, AppColors.logoGradientBottom],
              ),
            ),
            child: Icon(icon, size: 64, color: Colors.white),
          ),
          Positioned(
            right: -14,
            top: 104,
            child: Container(
              // A minimum height: the badge grows with a large font size.
              constraints: const BoxConstraints(minHeight: 29),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimens.radius),
                // Figma: drop shadow y 4, blur 12, 12 % black (Figma blur 12
                // is a Flutter blurRadius of about 10).
                boxShadow: const <BoxShadow>[
                  BoxShadow(color: Color(0x1F000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.of(context).accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
