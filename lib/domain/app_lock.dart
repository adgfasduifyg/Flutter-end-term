import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:pointycastle/export.dart';

/// 26/11/2026: the optional app lock (a 6-digit PIN, and fingerprint / face
/// when the phone has it) and the optional screenshot block. Both are off
/// by default and set in Settings > "BẢO MẬT".
///
/// The PIN is never stored: only `PBKDF2-HMAC-SHA256(PIN, random salt,
/// [AppLockPin.iterations])`, in the settings row, which the panic wipe
/// deletes (the lock goes with everything else). Five wrong PINs in a row
/// lock the keypad for 30 s, then the wait doubles.
abstract class AppLockService {
  /// The lock is on (a PIN is set).
  ValueListenable<bool> get lockEnabled;

  /// Fingerprint / face may unlock too.
  ValueListenable<bool> get biometricEnabled;

  /// FLAG_SECURE: no screenshots, screen recording or Recents thumbnail.
  ValueListenable<bool> get screenshotBlocked;

  /// The phone can check a fingerprint or face.
  Future<bool> biometricAvailable();

  /// Sets (or changes) the PIN; turns the lock on.
  Future<void> setPin(String pin);

  /// True for the right PIN. Counts wrong tries (see [lockoutRemaining]).
  Future<bool> verifyPin(String pin);

  /// Turns the lock off (and the biometric unlock with it).
  Future<void> disableLock();

  Future<void> setBiometricEnabled(bool value);

  /// Shows the system fingerprint / face prompt. True when it succeeded.
  Future<bool> authenticateBiometric(String reason);

  Future<void> setScreenshotBlocked(bool value);

  /// How long the keypad stays locked after too many wrong PINs.
  Duration get lockoutRemaining;
}

/// No lock, no screenshot block (tests and phones without the service).
class DisabledAppLockService implements AppLockService {
  const DisabledAppLockService();

  static final ValueNotifier<bool> _off = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get lockEnabled => _off;
  @override
  ValueListenable<bool> get biometricEnabled => _off;
  @override
  ValueListenable<bool> get screenshotBlocked => _off;
  @override
  Future<bool> biometricAvailable() async => false;
  @override
  Future<void> setPin(String pin) async {}
  @override
  Future<bool> verifyPin(String pin) async => true;
  @override
  Future<void> disableLock() async {}
  @override
  Future<void> setBiometricEnabled(bool value) async {}
  @override
  Future<bool> authenticateBiometric(String reason) async => false;
  @override
  Future<void> setScreenshotBlocked(bool value) async {}
  @override
  Duration get lockoutRemaining => Duration.zero;
}

/// PIN hashing: `pbkdf2-sha256$<iterations>$<salt b64>$<hash b64>`.
class AppLockPin {
  AppLockPin._();

  static const int length = 6;
  static const int iterations = 120000;
  static const int _saltBytes = 16;
  static const int _hashBytes = 32;

  /// Exactly [length] digits.
  static bool isValid(String pin) => RegExp(r'^\d{6}$').hasMatch(pin);

  /// A new salted hash of [pin] (runs in another isolate: ~0.1-0.3 s).
  static Future<String> hash(String pin, {int rounds = iterations}) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(List<int>.generate(_saltBytes, (_) => random.nextInt(256)));
    final digest = await Isolate.run(() => _derive(pin, salt, rounds));
    return 'pbkdf2-sha256\$$rounds\$${base64Encode(salt)}\$${base64Encode(digest)}';
  }

  /// True when [pin] matches [stored] (constant-time comparison).
  static Future<bool> verify(String pin, String stored) async {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != 'pbkdf2-sha256') return false;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null || rounds < 1) return false;
    final Uint8List salt;
    final Uint8List expected;
    try {
      salt = base64Decode(parts[2]);
      expected = base64Decode(parts[3]);
    } catch (_) {
      return false;
    }
    final digest = await Isolate.run(() => _derive(pin, salt, rounds));
    if (digest.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < digest.length; i++) {
      diff |= digest[i] ^ expected[i];
    }
    return diff == 0;
  }

  static Uint8List _derive(String pin, Uint8List salt, int rounds) {
    final kdf = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, rounds, _hashBytes));
    return kdf.process(Uint8List.fromList(utf8.encode(pin)));
  }
}

/// Wrong-PIN counter: 5 free tries, then 30 s, 60 s, 120 s... (at most 1 h).
class PinAttempts {
  PinAttempts({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const int freeTries = 5;
  static const Duration firstWait = Duration(seconds: 30);
  static const Duration maxWait = Duration(hours: 1);

  final DateTime Function() _clock;
  int _failures = 0;
  DateTime? _until;

  Duration get remaining {
    final until = _until;
    if (until == null) return Duration.zero;
    final left = until.difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }

  void failed() {
    _failures++;
    if (_failures >= freeTries) {
      final step = _failures - freeTries;
      var wait = firstWait * (1 << min(step, 7));
      if (wait > maxWait) wait = maxWait;
      _until = _clock().add(wait);
    }
  }

  void succeeded() {
    _failures = 0;
    _until = null;
  }
}
