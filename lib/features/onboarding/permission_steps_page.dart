import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../app/app_actions.dart';
import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/icon_circle.dart';
import '../../domain/chat_models.dart';
import 'widgets/onboarding_layout.dart';
import 'widgets/tor_choice_card.dart';
import '../../l10n/l10n.dart';

/// Screens 05-07: the three permission steps of the first launch.
///
/// 1. Internet: granted at install, so the button only checks that a relay is
///    reachable. Module 5: this step also offers "Kết nối qua mạng Tor"; when
///    it is on, the button starts Tor and waits for it instead (no direct
///    connection to any relay). 2. Notifications: system dialog (or app settings when it was
///    blocked). 3. Background: "ignore battery optimizations" dialog, then the
///    onboarding is completed. The state is checked again whenever the app
///    comes back to the foreground (the user may have changed it in Settings).
class PermissionStepsPage extends StatefulWidget {
  const PermissionStepsPage({super.key, this.initialStep = 0});

  /// Step shown first (0-2). Used by tests and screenshots.
  final int initialStep;

  @override
  State<PermissionStepsPage> createState() => _PermissionStepsPageState();
}

class _PermissionStepsPageState extends State<PermissionStepsPage> with WidgetsBindingObserver {
  static const int _internet = 0;
  static const int _notifications = 1;
  static const int _background = 2;

  late int _step;
  PermissionSnapshot? _snapshot;
  bool _busy = false;
  bool _finishing = false;

  // Results of the last attempt on each step, shown as a note.
  bool _internetFailed = false;
  bool _torFailed = false;
  bool _notificationsDenied = false;
  bool _backgroundDenied = false;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(_internet, _background);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system dialog or from Settings: read the state again.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final permissions = AppScope.of(context).permissions;
    try {
      final snapshot = await permissions.check();
      if (mounted) setState(() => _snapshot = snapshot);
    } catch (_) {
      // Keep the last known state; the buttons still work.
    }
  }

  bool get _notificationsGranted => _snapshot?.notificationsGranted ?? false;
  bool get _backgroundGranted => _snapshot?.batteryOptimizationIgnored ?? false;

  void _goTo(int step) => setState(() => _step = step);

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkInternet() => _run(() async {
    final s = AppScope.of(context);
    if (s.settings.useTor.value) {
      // Module 5: Tor's first start downloads the list of Tor nodes and can
      // take a few minutes on a slow network.
      bool ready;
      try {
        ready = await s.relays.prepareTor();
      } catch (_) {
        ready = false;
      }
      if (!mounted) return;
      setState(() {
        _internetFailed = false;
        _torFailed = !ready;
      });
      if (ready) _goTo(_notifications);
      return;
    }
    final permissions = s.permissions;
    bool online;
    try {
      online = await permissions.checkInternet();
    } catch (_) {
      online = false;
    }
    if (!mounted) return;
    setState(() {
      _internetFailed = !online;
      _torFailed = false;
    });
    if (online) _goTo(_notifications);
  });

  /// Module 5: the Tor switch of step 1 (saved at once; nothing is connected
  /// before the onboarding is completed).
  Future<void> _setUseTor(bool value) async {
    if (_busy) return;
    setState(() {
      _internetFailed = false;
      _torFailed = false;
    });
    await AppScope.of(context).relays.setUseTor(value);
  }

  Future<void> _requestNotifications() async {
    if (_notificationsGranted) {
      _goTo(_background);
      return;
    }
    await _run(() async {
      final permissions = AppScope.of(context).permissions;
      bool granted;
      try {
        granted = await permissions.requestNotifications();
      } catch (_) {
        granted = false;
      }
      if (!mounted) return;
      if (granted) {
        // Move on at once: check() can take a few seconds when offline.
        setState(() => _notificationsDenied = false);
        _goTo(_background);
        unawaited(_refresh());
        return;
      }
      await _refresh();
      if (!mounted) return;
      setState(() => _notificationsDenied = !_notificationsGranted);
    });
  }

  Future<void> _requestBackground() async {
    if (_backgroundGranted) {
      await _finish();
      return;
    }
    await _run(() async {
      final permissions = AppScope.of(context).permissions;
      bool granted;
      try {
        granted = await permissions.requestIgnoreBatteryOptimizations();
      } catch (_) {
        granted = false;
      }
      if (!mounted) return;
      if (granted) {
        // Shows "Hoàn tất" if finishing fails and the user stays here.
        unawaited(_refresh());
        await _finish();
        return;
      }
      await _refresh();
      if (!mounted) return;
      setState(() => _backgroundDenied = !_backgroundGranted);
    });
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await AppActions.completeOnboarding(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _finishing = false);
      messenger?.showSnackBar(SnackBar(content: Text(l10n.couldNotFinishPleaseTryAgain)));
    }
  }

  void _openBatteryGuide() => Navigator.pushNamed(context, AppRoutes.batteryGuide);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == _internet,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > _internet) _goTo(_step - 1);
      },
      child: OnboardingScaffold(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(key: ValueKey<int>(_step), child: _buildStep()),
        ),
      ),
    );
  }

  Widget _buildStep() {
    final dots = PageDots(count: 3, index: _step);
    final loading = _busy || _finishing;
    switch (_step) {
      case _internet:
        final useTor = AppScope.of(context).settings.useTor;
        return ValueListenableBuilder<bool>(
          valueListenable: useTor,
          builder: (context, tor, _) {
            final failed = tor ? _torFailed : _internetFailed;
            return PermissionLayout(
              label: l10n.step13,
              icon: LucideIcons200.wifi,
              badge: LucideIcons600.signalHigh,
              title: l10n.wiFiAndMobileData,
              body: l10n.hahaSendsAndReceivesMessagesThrough,
              minExtraGap: 16,
              extra: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TorChoiceCard(value: tor, enabled: !_busy, onChanged: _setUseTor),
                  if (tor && _busy) ...<Widget>[
                    const SizedBox(height: 12),
                    StatusNote(
                      text: l10n.connectingToTheTorNetworkThe,
                      icon: LucideIcons.shield,
                      color: AppPalette.of(context).accent,
                    ),
                  ] else if (tor && _torFailed) ...<Widget>[
                    const SizedBox(height: 12),
                    StatusNote(
                      text: l10n.couldNotConnectToTheTor,
                      icon: LucideIcons.shieldAlert,
                      color: AppColors.danger,
                    ),
                  ] else if (!tor && _internetFailed) ...<Widget>[
                    const SizedBox(height: 12),
                    StatusNote(
                      text: l10n.noInternetConnectionYetTurnOn,
                      icon: LucideIcons.wifiOff,
                      color: AppColors.danger,
                    ),
                  ],
                ],
              ),
              dots: dots,
              buttonLabel: failed ? l10n.tryAgain : l10n.allowConnection,
              onButton: _checkInternet,
              buttonLoading: loading,
              // Relays (or Tor) can be blocked on some networks: never trap
              // the user here. Haha keeps trying in the background.
              secondaryLabel: failed ? l10n.later : null,
              onSecondary: _busy ? null : () => _goTo(_notifications),
            );
          },
        );
      case _notifications:
        final granted = _notificationsGranted;
        return PermissionLayout(
          label: l10n.step23,
          icon: LucideIcons200.bell,
          title: l10n.getMessageNotifications,
          body: l10n.letHahaTellYouAboutNew,
          minExtraGap: 16,
          extra: granted
              ? StatusNote(
                  text: l10n.notificationsAreOn,
                  icon: LucideIcons.circleCheck,
                  color: AppColors.success,
                )
              : _notificationsDenied
              ? StatusNote(
                  text: l10n.notificationsAreNotOnYouCan,
                  icon: LucideIcons.bellOff,
                  color: AppColors.danger,
                )
              : null,
          dots: dots,
          buttonLabel: granted ? l10n.continueText : l10n.allowNotifications,
          onButton: _requestNotifications,
          buttonLoading: loading,
          secondaryLabel: granted ? null : l10n.later,
          onSecondary: _busy ? null : () => _goTo(_background),
        );
      default:
        final granted = _backgroundGranted;
        return PermissionLayout(
          label: l10n.step33,
          icon: LucideIcons200.refreshCw,
          title: l10n.allowRunningInTheBackground,
          body: l10n.keepsTheRelayConnectionWhenYou,
          extraOffset: 63,
          extra: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: OnboardingLink(
                  label: l10n.seeHowToTurnOffBattery,
                  onPressed: _openBatteryGuide,
                ),
              ),
              if (granted || _backgroundDenied) const SizedBox(height: 12),
              if (granted)
                StatusNote(
                  text: l10n.hahaMayRunInTheBackground,
                  icon: LucideIcons.circleCheck,
                  color: AppColors.success,
                )
              else if (_backgroundDenied)
                StatusNote(
                  text: l10n.hahaMayNotRunInThe,
                  icon: LucideIcons.batteryWarning,
                  color: AppColors.danger,
                ),
            ],
          ),
          dots: dots,
          buttonLabel: granted ? l10n.finish : l10n.allowRunningInTheBackground,
          onButton: _requestBackground,
          buttonLoading: loading,
          secondaryLabel: granted ? null : l10n.later,
          onSecondary: loading ? null : _finish,
        );
    }
  }
}
