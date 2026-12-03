import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_actions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/haha_logo.dart';
import 'about_tab.dart';
import 'settings_tab.dart';
import 'widgets/settings_widgets.dart';
import '../../l10n/l10n.dart';

/// Screens 20-23: logo, app name and version, then a segmented control that
/// switches between "Giới thiệu" ([initialTab] 0) and "Cài đặt" (1).
///
/// The close button stays at the top right; once the header is scrolled away
/// a bar with the tab name appears (frames 21, 23). Tapping the logo 3 times
/// wipes all data, like everywhere else.
class AboutSettingsPage extends StatefulWidget {
  const AboutSettingsPage({super.key, this.initialTab = 0});

  /// 0 = "Giới thiệu", 1 = "Cài đặt".
  final int initialTab;

  @override
  State<AboutSettingsPage> createState() => _AboutSettingsPageState();
}

class _AboutSettingsPageState extends State<AboutSettingsPage> {
  static List<String> get _tabs => <String>[l10n.about, l10n.settings];

  /// Height of the top bar under the status bar (Figma: 90 - 36).
  static const double _barHeight = 54;

  /// Offset after which the app name is under the bar and the title shows.
  static const double _titleOffset = 140;

  late int _tab = widget.initialTab == 1 ? 1 : 0;
  bool _scrolled = false;
  bool _showTitle = false;

  bool _onScroll(Notification n) {
    ScrollMetrics? metrics;
    if (n is ScrollNotification && n.depth == 0) metrics = n.metrics;
    if (n is ScrollMetricsNotification && n.depth == 0) metrics = n.metrics;
    if (metrics == null || metrics.axis != Axis.vertical) return false;
    final pixels = metrics.pixels;
    // Some notifications come during layout (content height changed when
    // switching tabs): apply them after the frame.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _updateBar(pixels));
    } else {
      _updateBar(pixels);
    }
    return false;
  }

  void _updateBar(double pixels) {
    if (!mounted) return;
    final scrolled = pixels > 0;
    final showTitle = pixels > _titleOffset;
    if (scrolled == _scrolled && showTitle == _showTitle) return;
    setState(() {
      _scrolled = scrolled;
      _showTitle = showTitle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: base.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: p.groupedBackground,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: p.groupedBackground,
        // Replaces the Material 3 body style (letter spacing, line height)
        // that would leak into AppTextStyles: Figma uses neither.
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: <Widget>[
                NotificationListener<Notification>(
                  onNotification: _onScroll,
                  child: ListView(
                    primary: true,
                    padding: EdgeInsets.only(top: 48, bottom: bottomInset + 32),
                    children: <Widget>[
                      _Header(onTripleTap: () => AppActions.panicWipe(context)),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SegmentedPill(
                          labels: _tabs,
                          selected: _tab,
                          trackColor: p.segmented,
                          hitPadding: const EdgeInsets.only(top: 4),
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                      ),
                      if (_tab == 0) const AboutTab() else const SettingsTab(),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: _barHeight,
                  child: _TopBar(
                    title: _tabs[_tab],
                    showBackground: _scrolled,
                    showTitle: _showTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo (triple tap = wipe), "Haha", tagline and version.
class _Header extends StatelessWidget {
  const _Header({required this.onTripleTap});

  final VoidCallback onTripleTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: <Widget>[
        HahaLogo(size: 88, tail: false, onTripleTap: onTripleTap),
        const SizedBox(height: 12),
        Text('Haha', style: AppTextStyles.brandTitle.copyWith(color: p.textPrimary)),
        const SizedBox(height: 4),
        // Side padding and centered lines when a large font wraps it.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.privateMessagingOverNostr,
            textAlign: TextAlign.center,
            style: AppTextStyles.chatPreview.copyWith(color: p.textSecondary),
          ),
        ),
        const SizedBox(height: 6),
        Text(l10n.version100, style: AppTextStyles.listTime.copyWith(color: p.textSecondary)),
      ],
    );
  }
}

/// Close button, plus the page background and centered title once scrolled.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.showBackground, required this.showTitle});

  final String title;
  final bool showBackground;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      color: showBackground ? p.groupedBackground : p.groupedBackground.withValues(alpha: 0),
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 64,
            right: 64,
            top: 14,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: showTitle
                  ? Text(
                      title,
                      key: ValueKey<String>(title),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned(
            top: 1,
            right: 9,
            child: IconButton(
              tooltip: l10n.close,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.maybePop(context),
              icon: Icon(LucideIcons.x, size: 26, color: AppPalette.of(context).accent),
            ),
          ),
        ],
      ),
    );
  }
}
