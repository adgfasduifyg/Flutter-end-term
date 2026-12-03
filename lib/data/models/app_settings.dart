import 'package:isar_community/isar.dart';

part 'app_settings.g.dart';

/// Single row (id 0) of app preferences and sync state.
@collection
class AppSettings {
  Id id = 0;

  bool onboardingCompleted = false;

  /// 0 = system, 1 = light, 2 = dark (same order as Flutter's ThemeMode).
  int themeMode = 0;

  bool hideNotificationContent = true;
  bool backgroundEnabled = true;

  /// Before 28/11/2026: the nickname chosen in "Tài khoản", in clear. Now
  /// sealed in [privateCipher] with the relay list and the PIN hash
  /// (`PrivateSettings` in `sealed_rows.dart`); the three old columns stay
  /// empty.
  @Name('nickname')
  String? legacyNickname;

  /// 28/11/2026: nickname, relay list and PIN hash (AES-GCM JSON).
  List<byte>? privateCipher;

  /// Unix seconds of the last end-of-stored-events from the inbox
  /// subscription. Gift wraps carry timestamps up to 24 hours in the past,
  /// so the next subscription asks from (this - 24 hours), but never from
  /// more than 72 hours ago (the receive window).
  int lastInboxSyncAt = 0;

  /// Whether our NIP-17 inbox relay list (kind 10050) was published.
  bool inboxRelayListPublished = false;

  /// Module 5: connect to relays through Tor ("Mạng Tor").
  bool useTor = false;

  /// Module 5, before 28/11/2026: relays in use and spares (JSON of
  /// `RelayDirectory`), in clear. Now in [privateCipher].
  @Name('relayDirectory')
  String? legacyRelayDirectory;

  /// UI language: 'vi' (default when null) or 'en'.
  String? language;

  /// App lock (26/11/2026), before 28/11/2026: PBKDF2 hash of the 6-digit
  /// PIN, in clear (a 6-digit PIN is quickly brute-forced from its hash).
  /// Now in [privateCipher].
  @Name('appLockPinHash')
  String? legacyAppLockPinHash;

  /// App lock: fingerprint / face may unlock too.
  bool biometricUnlock = false;

  /// FLAG_SECURE: no screenshots, screen recording or Recents thumbnail.
  bool screenshotBlock = false;

  /// Module 10 (27/11/2026): colour theme as `ColorTheme.encode` text;
  /// null = Haha blue. Reset by the panic wipe.
  String? colorTheme;
}
