import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:isar_community/isar.dart';

import '../../domain/color_theme.dart';
import '../../domain/services.dart';
import '../../relays/relay_manager.dart' show RelayDirectoryStore;
import '../local/at_rest_cipher.dart';
import '../local/isar_database.dart';
import '../local/sealed_rows.dart';
import '../models/app_settings.dart';

/// [SettingsService] stored in the [AppSettings] row (id 0). The notifiers
/// always match what is saved: a value changes only after it was written
/// (and not at all when a wipe dropped the write).
class SettingsRepository implements SettingsService, RelayDirectoryStore {
  SettingsRepository._(this._isar, this._cipher, AppSettings s, PrivateSettings private)
    : _themeMode = ValueNotifier<ThemeMode>(themeModeFromIndex(s.themeMode)),
      _onboardingCompleted = s.onboardingCompleted,
      _hideNotificationContent = ValueNotifier<bool>(s.hideNotificationContent),
      _backgroundEnabled = ValueNotifier<bool>(s.backgroundEnabled),
      _useTor = ValueNotifier<bool>(s.useTor),
      _language = ValueNotifier<String>(s.language ?? 'vi'),
      appLockPinHash = ValueNotifier<String?>(private.appLockPinHash),
      biometricUnlock = ValueNotifier<bool>(s.biometricUnlock),
      screenshotBlock = ValueNotifier<bool>(s.screenshotBlock),
      _colorTheme = ValueNotifier<ColorTheme>(ColorTheme.decode(s.colorTheme));

  static Future<SettingsRepository> load(Isar isar, AtRestCipher cipher) async {
    final s = await IsarDatabase.readSettings(isar);
    return SettingsRepository._(isar, cipher, s, PrivateSettings.of(s, cipher));
  }

  final Isar _isar;
  final AtRestCipher _cipher;
  final ValueNotifier<ThemeMode> _themeMode;
  bool _onboardingCompleted;
  final ValueNotifier<bool> _hideNotificationContent;
  final ValueNotifier<bool> _backgroundEnabled;
  final ValueNotifier<bool> _useTor;
  final ValueNotifier<String> _language;

  /// 26/11/2026, app lock (used by `AppLockServiceImpl`).
  final ValueNotifier<String?> appLockPinHash;
  final ValueNotifier<bool> biometricUnlock;
  final ValueNotifier<bool> screenshotBlock;
  final ValueNotifier<ColorTheme> _colorTheme;

  Future<void> setAppLockPinHash(String? value) async {
    if (await IsarDatabase.updatePrivate(_isar, _cipher, (s) => s.appLockPinHash = value)) {
      appLockPinHash.value = value;
    }
  }

  Future<void> setBiometricUnlock(bool value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.biometricUnlock = value)) {
      biometricUnlock.value = value;
    }
  }

  Future<void> setScreenshotBlock(bool value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.screenshotBlock = value)) {
      screenshotBlock.value = value;
    }
  }

  /// 0 = system, 1 = light, 2 = dark; anything else means system.
  static ThemeMode themeModeFromIndex(int value) {
    switch (value) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static int themeModeToIndex(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 0;
      case ThemeMode.light:
        return 1;
      case ThemeMode.dark:
        return 2;
    }
  }

  @override
  ValueListenable<ThemeMode> get themeMode => _themeMode;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.themeMode = themeModeToIndex(mode))) {
      _themeMode.value = mode;
    }
  }

  @override
  bool get onboardingCompleted => _onboardingCompleted;

  @override
  Future<void> setOnboardingCompleted(bool value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.onboardingCompleted = value)) {
      _onboardingCompleted = value;
    }
  }

  @override
  ValueListenable<bool> get hideNotificationContent => _hideNotificationContent;

  @override
  Future<void> setHideNotificationContent(bool value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.hideNotificationContent = value)) {
      _hideNotificationContent.value = value;
    }
  }

  @override
  ValueListenable<bool> get backgroundEnabled => _backgroundEnabled;

  @override
  Future<void> setBackgroundEnabled(bool value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.backgroundEnabled = value)) {
      _backgroundEnabled.value = value;
    }
  }

  @override
  ValueListenable<bool> get useTor => _useTor;

  @override
  Future<void> setUseTor(bool value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.useTor = value)) {
      _useTor.value = value;
    }
  }

  @override
  ValueListenable<String> get language => _language;

  @override
  Future<void> setLanguage(String value) async {
    if (await IsarDatabase.updateSettings(_isar, (s) => s.language = value)) {
      _language.value = value;
    }
  }

  @override
  ValueListenable<ColorTheme> get colorTheme => _colorTheme;

  @override
  Future<void> setColorTheme(ColorTheme theme) async {
    final value = theme.toReadable();
    final text = value.isDefault ? null : value.encode();
    if (await IsarDatabase.updateSettings(_isar, (s) => s.colorTheme = text)) {
      _colorTheme.value = value;
    }
  }

  /// Module 5: the saved relay list (`RelayDirectory.encode`), or null.
  @override
  Future<String?> loadRelayDirectory() async =>
      (await IsarDatabase.readPrivate(_isar, _cipher)).relayDirectory;

  @override
  Future<void> saveRelayDirectory(String encoded) async {
    await IsarDatabase.updatePrivate(_isar, _cipher, (s) => s.relayDirectory = encoded);
  }

  /// Writes a default settings row (also clearing the nickname and the sync
  /// state) and resets the notifiers. Used by the wipe.
  Future<void> resetToDefaults() async {
    // 28/11/2026: everything goes back to a new install, the language too.
    final defaults = AppSettings()..id = IsarDatabase.settingsId;
    await _isar.writeTxn(() => _isar.appSettings.put(defaults));
    _themeMode.value = themeModeFromIndex(defaults.themeMode);
    _onboardingCompleted = defaults.onboardingCompleted;
    _hideNotificationContent.value = defaults.hideNotificationContent;
    _backgroundEnabled.value = defaults.backgroundEnabled;
    _useTor.value = defaults.useTor;
    _language.value = defaults.language ?? 'vi';
    appLockPinHash.value = null;
    biometricUnlock.value = defaults.biometricUnlock;
    screenshotBlock.value = defaults.screenshotBlock;
    _colorTheme.value = ColorTheme.decode(defaults.colorTheme);
  }
}
