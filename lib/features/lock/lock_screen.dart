import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/haha_logo.dart';
import '../../domain/app_lock.dart';
import '../../l10n/l10n.dart';

/// 26/11/2026: covers the whole app while it is locked (above the
/// navigator, so the open screens keep their state underneath). Locks when
/// Haha starts with the lock on, and when it comes back after more than
/// [lockAfter] in the background (a short trip to the file picker or a
/// permission dialog does not lock).
class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.lock,
    required this.child,
    this.onPanic,
    this.lockAtStart = true,
  });

  final AppLockService lock;
  final Widget child;

  /// Three taps on the logo of the lock screen: the panic wipe.
  final VoidCallback? onPanic;

  /// False before onboarding is done (nothing to protect yet).
  final bool lockAtStart;

  static const Duration lockAfter = Duration(seconds: 30);

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  late bool _locked = widget.lockAtStart && widget.lock.lockEnabled.value;
  DateTime? _hiddenAt;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    widget.lock.lockEnabled.addListener(_onEnabledChanged);
    _lifecycle = AppLifecycleListener(onHide: () => _hiddenAt ??= DateTime.now(), onShow: _onShow);
  }

  @override
  void dispose() {
    widget.lock.lockEnabled.removeListener(_onEnabledChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  /// Turned off (or wiped): unlock.
  void _onEnabledChanged() {
    if (!widget.lock.lockEnabled.value && _locked) setState(() => _locked = false);
  }

  void _onShow() {
    final hidden = _hiddenAt;
    _hiddenAt = null;
    if (hidden == null || !widget.lock.lockEnabled.value || _locked) return;
    if (DateTime.now().difference(hidden) >= AppLockGate.lockAfter) {
      setState(() => _locked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Hidden from screen readers and taps while locked.
        ExcludeSemantics(
          excluding: _locked,
          child: IgnorePointer(ignoring: _locked, child: widget.child),
        ),
        if (_locked)
          LockScreen(
            key: const Key('lock-screen'),
            lock: widget.lock,
            onUnlocked: () => setState(() => _locked = false),
            onPanic: widget.onPanic,
          ),
      ],
    );
  }
}

/// The lock screen: the logo, six dots, a keypad, and the fingerprint / face
/// button when it is on.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.lock, required this.onUnlocked, this.onPanic});

  final AppLockService lock;
  final VoidCallback onUnlocked;
  final VoidCallback? onPanic;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = '';
  String? _error;
  bool _checking = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.lock.lockoutRemaining > Duration.zero) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _biometric());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _biometric() async {
    if (!widget.lock.biometricEnabled.value) return;
    final ok = await widget.lock.authenticateBiometric(l10n.lockBiometricReason);
    if (ok && mounted) widget.onUnlocked();
  }

  Future<void> _digit(String d) async {
    if (_checking || _pin.length >= AppLockPin.length) return;
    if (widget.lock.lockoutRemaining > Duration.zero) return;
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length < AppLockPin.length) return;
    setState(() => _checking = true);
    final ok = await widget.lock.verifyPin(_pin);
    if (!mounted) return;
    if (ok) {
      widget.onUnlocked();
      return;
    }
    setState(() {
      _checking = false;
      _pin = '';
      _error = l10n.lockWrongPin;
    });
  }

  void _back() {
    if (_pin.isEmpty || _checking) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final wait = widget.lock.lockoutRemaining;
    // 28/11/2026: waits of a minute or more (up to 1 hour) in minutes.
    final message = wait <= Duration.zero
        ? (_error ?? l10n.lockEnterPin)
        : wait >= const Duration(minutes: 1)
        ? l10n.lockTooManyTriesMinutes((wait.inSeconds + 59) ~/ 60)
        : l10n.lockTooManyTries(wait.inSeconds + 1);
    return Material(
      color: p.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                HahaLogo(size: 72, onTripleTap: widget.onPanic),
                const SizedBox(height: 20),
                Text(
                  message,
                  key: const Key('lock-message'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.rowTitle.copyWith(
                    color: _error != null || wait > Duration.zero
                        ? AppColors.danger
                        : p.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                PinDots(filled: _pin.length),
                const SizedBox(height: 24),
                PinPad(
                  onDigit: _digit,
                  onBack: _back,
                  extra: widget.lock.biometricEnabled.value
                      ? IconButton(
                          key: const Key('lock-biometric'),
                          // No tooltip: the lock screen sits above the
                          // navigator, outside any Overlay.
                          icon: Semantics(
                            label: l10n.lockUseBiometric,
                            child: Icon(LucideIcons.fingerprint, color: AppPalette.of(context).accent),
                          ),
                          iconSize: 30,
                          onPressed: _biometric,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Six circles, the first [filled] of them full.
class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: l10n.lockDigitsEntered(filled),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < AppLockPin.length; i++)
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < filled ? AppPalette.of(context).accent : Colors.transparent,
                border: Border.all(color: AppPalette.of(context).accent, width: 2),
              ),
            ),
        ],
      ),
    );
  }
}

/// 0-9 keypad with a delete key and an optional [extra] key (fingerprint).
class PinPad extends StatelessWidget {
  const PinPad({super.key, required this.onDigit, required this.onBack, this.extra});

  final void Function(String digit) onDigit;
  final VoidCallback onBack;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget key(String d) => SizedBox(
      width: 76,
      height: 64,
      child: TextButton(
        key: Key('pin-$d'),
        onPressed: () => onDigit(d),
        style: TextButton.styleFrom(shape: const CircleBorder()),
        child: Text(d, style: TextStyle(fontSize: 28, color: p.textPrimary)),
      ),
    );
    Widget row(List<Widget> keys) => Row(mainAxisSize: MainAxisSize.min, children: keys);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        row(<Widget>[key('1'), key('2'), key('3')]),
        row(<Widget>[key('4'), key('5'), key('6')]),
        row(<Widget>[key('7'), key('8'), key('9')]),
        row(<Widget>[
          SizedBox(width: 76, height: 64, child: Center(child: extra)),
          key('0'),
          SizedBox(
            width: 76,
            height: 64,
            child: IconButton(
              key: const Key('pin-back'),
              icon: Semantics(
                label: l10n.lockDelete,
                child: Icon(LucideIcons.delete, color: p.textSecondary),
              ),
              onPressed: onBack,
            ),
          ),
        ]),
      ],
    );
  }
}

/// Asks for a new PIN twice. Returns it, or null when cancelled.
Future<String?> showPinSetup(BuildContext context) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute<String>(builder: (_) => const _PinSetupPage(), fullscreenDialog: true),
  );
}

/// Asks for the current PIN (to turn the lock off or change it). True when
/// it was right.
Future<bool> confirmPin(BuildContext context, AppLockService lock) async {
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(builder: (_) => _PinConfirmPage(lock: lock), fullscreenDialog: true),
  );
  return ok ?? false;
}

class _PinSetupPage extends StatefulWidget {
  const _PinSetupPage();

  @override
  State<_PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends State<_PinSetupPage> {
  String _first = '';
  String _pin = '';
  String? _error;

  void _digit(String d) {
    if (_pin.length >= AppLockPin.length) return;
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length < AppLockPin.length) return;
    if (_first.isEmpty) {
      setState(() {
        _first = _pin;
        _pin = '';
      });
    } else if (_pin == _first) {
      Navigator.of(context).pop(_pin);
    } else {
      setState(() {
        _first = '';
        _pin = '';
        _error = l10n.lockPinsDiffer;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lockSetPinTitle)),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _error ?? (_first.isEmpty ? l10n.lockChoosePin : l10n.lockRepeatPin),
                key: const Key('pin-setup-message'),
                textAlign: TextAlign.center,
                style: AppTextStyles.rowTitle.copyWith(
                  color: _error != null ? AppColors.danger : p.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              PinDots(filled: _pin.length),
              const SizedBox(height: 24),
              PinPad(
                onDigit: _digit,
                onBack: () {
                  if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinConfirmPage extends StatefulWidget {
  const _PinConfirmPage({required this.lock});

  final AppLockService lock;

  @override
  State<_PinConfirmPage> createState() => _PinConfirmPageState();
}

class _PinConfirmPageState extends State<_PinConfirmPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lockConfirmTitle)),
      body: LockScreen(lock: widget.lock, onUnlocked: () => Navigator.of(context).pop(true)),
    );
  }
}
