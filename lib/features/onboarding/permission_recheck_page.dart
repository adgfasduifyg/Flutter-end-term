import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/chat_models.dart';
import 'widgets/onboarding_layout.dart';
import '../../l10n/l10n.dart';

/// Screen 29: shown at launch when notifications or the battery exemption
/// were turned off. Lists the state of each permission, asks again for the
/// missing ones and opens the chat list once everything is on. Opened from
/// Settings ("Quyền của ứng dụng") it stays open and goes back when closed.
class PermissionRecheckPage extends StatefulWidget {
  const PermissionRecheckPage({super.key});

  /// Time Android needs to bring Settings to the front after a request
  /// opened it (the app then stops being "resumed").
  static const Duration settleDelay = Duration(milliseconds: 500);

  @override
  State<PermissionRecheckPage> createState() => _PermissionRecheckPageState();
}

class _PermissionRecheckPageState extends State<PermissionRecheckPage> with WidgetsBindingObserver {
  PermissionSnapshot? _snapshot;
  bool _busy = false;
  bool _left = false;
  Completer<void>? _resumed;

  /// Opened on top of another page (from Settings) rather than at launch.
  bool get _onTop => !(ModalRoute.of(context)?.isFirst ?? true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _completeResumed();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from a system dialog or from Settings.
    if (state == AppLifecycleState.resumed) {
      _completeResumed();
      _refresh();
    }
  }

  void _completeResumed() {
    final resumed = _resumed;
    _resumed = null;
    if (resumed != null && !resumed.isCompleted) resumed.complete();
  }

  bool get _inForeground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  /// Waits until Haha is on screen again. When the notification request
  /// opened Settings, the next system dialog must wait for the user to come
  /// back instead of opening behind (or over) the Settings page.
  Future<void> _backInForeground() async {
    await Future<void>.delayed(PermissionRecheckPage.settleDelay);
    while (mounted && !_left && !_inForeground) {
      await (_resumed ??= Completer<void>()).future;
    }
  }

  /// Reads the permissions again and leaves when everything is on.
  Future<void> _refresh() async {
    if (!mounted || _left) return;
    final permissions = AppScope.of(context).permissions;
    try {
      final snapshot = await permissions.check();
      if (!mounted || _left) return;
      setState(() => _snapshot = snapshot);
      if (snapshot.allGranted && !_onTop) _leave();
    } catch (_) {
      // Keep the last known state; the buttons still work.
    }
  }

  /// Back to Settings when opened from there, else on to the chat list.
  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    if (_onTop) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.chats);
    }
  }

  /// "Bật lại quyền": asks for each missing permission in turn (system
  /// dialogs; the notification settings when the dialog is blocked).
  Future<void> _enable() async {
    if (_busy || _left) return;
    setState(() => _busy = true);
    final permissions = AppScope.of(context).permissions;
    try {
      var snapshot = _snapshot ?? await permissions.check();
      if (!snapshot.notificationsGranted) {
        final granted = await _try(permissions.requestNotifications);
        if (!granted) await _backInForeground();
        if (!mounted || _left) return;
        snapshot = await permissions.check();
      }
      if (!mounted || _left) return;
      if (!snapshot.batteryOptimizationIgnored) {
        await _try(permissions.requestIgnoreBatteryOptimizations);
      }
    } catch (_) {
      // A failed check leaves the list as it is.
    } finally {
      if (mounted && !_left) {
        setState(() => _busy = false);
        await _refresh();
      }
    }
  }

  static Future<bool> _try(Future<bool> Function() request) async {
    try {
      return await request();
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _snapshot;
    final allOn = s != null && s.allGranted;
    return OnboardingScaffold(
      child: PermissionLayout(
        label: l10n.permissionCheck,
        icon: allOn ? LucideIcons200.shieldCheck : LucideIcons200.shieldAlert,
        title: allOn ? l10n.hahaSPermissions : l10n.turnHahaSPermissionsBackOn,
        body: allOn ? l10n.everyPermissionHahaNeedsIsOn : l10n.hahaChecksItsPermissionsAtEvery,
        extra: s == null
            ? null
            : InfoCard(
                rows: <InfoRow>[
                  _row(l10n.internetConnection, s.internetAvailable),
                  _row(l10n.notifications, s.notificationsGranted),
                  _row(l10n.background, s.batteryOptimizationIgnored),
                ],
              ),
        buttonLabel: allOn ? 'Xong' : l10n.turnPermissionsBackOn,
        onButton: allOn ? _leave : _enable,
        buttonLoading: _busy,
        secondaryLabel: allOn ? null : l10n.later,
        onSecondary: allOn ? null : _leave,
      ),
    );
  }

  static InfoRow _row(String name, bool on) {
    return InfoRow(
      marker: RoundMarker(
        color: on ? AppColors.accent : AppColors.danger,
        icon: on ? LucideIcons600.check : LucideIcons600.x,
      ),
      text: on ? l10n.permissionStateOn(name) : l10n.permissionStateOff(name),
    );
  }
}
