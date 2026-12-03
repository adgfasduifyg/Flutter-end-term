import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import '../data/repositories/settings_repository.dart';
import '../domain/app_lock.dart';
import '../platform/android_bridge.dart';

/// [AppLockService] on the settings row, Android's FLAG_SECURE (through
/// `haha/platform`) and the system biometric prompt (package local_auth).
class AppLockServiceImpl implements AppLockService {
  AppLockServiceImpl({
    required SettingsRepository settings,
    required this._bridge,
    LocalAuthentication? auth,
  }) : _settings = settings,
       _auth = auth ?? LocalAuthentication() {
    _lockEnabled.value = settings.appLockPinHash.value != null;
    settings.appLockPinHash.addListener(() {
      _lockEnabled.value = settings.appLockPinHash.value != null;
    });
    // The panic wipe resets the settings: Android follows.
    settings.screenshotBlock.addListener(_applyScreen);
    unawaited(_applyScreen());
  }

  final SettingsRepository _settings;
  final AndroidBridge _bridge;
  final LocalAuthentication _auth;
  final ValueNotifier<bool> _lockEnabled = ValueNotifier<bool>(false);
  final PinAttempts _attempts = PinAttempts();

  Future<void> _applyScreen() async {
    try {
      await _bridge.setSecureScreen(_settings.screenshotBlock.value);
    } catch (_) {
      // No activity yet: MainActivity applies the saved choice itself.
    }
  }

  @override
  ValueListenable<bool> get lockEnabled => _lockEnabled;

  @override
  ValueListenable<bool> get biometricEnabled => _settings.biometricUnlock;

  @override
  ValueListenable<bool> get screenshotBlocked => _settings.screenshotBlock;

  @override
  Future<bool> biometricAvailable() async {
    try {
      return await _auth.canCheckBiometrics && (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setPin(String pin) async {
    if (!AppLockPin.isValid(pin)) throw ArgumentError('PIN must be 6 digits');
    await _settings.setAppLockPinHash(await AppLockPin.hash(pin));
    _attempts.succeeded();
  }

  @override
  Future<bool> verifyPin(String pin) async {
    if (lockoutRemaining > Duration.zero) return false;
    final stored = _settings.appLockPinHash.value;
    if (stored == null) return true;
    final ok = AppLockPin.isValid(pin) && await AppLockPin.verify(pin, stored);
    if (ok) {
      _attempts.succeeded();
    } else {
      _attempts.failed();
    }
    return ok;
  }

  @override
  Future<void> disableLock() async {
    await _settings.setAppLockPinHash(null);
    await _settings.setBiometricUnlock(false);
  }

  @override
  Future<void> setBiometricEnabled(bool value) => _settings.setBiometricUnlock(value);

  @override
  Future<bool> authenticateBiometric(String reason) async {
    if (!_settings.biometricUnlock.value) return false;
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      if (ok) _attempts.succeeded();
      return ok;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setScreenshotBlocked(bool value) => _settings.setScreenshotBlock(value);

  @override
  Duration get lockoutRemaining => _attempts.remaining;
}
