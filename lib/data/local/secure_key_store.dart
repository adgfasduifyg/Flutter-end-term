import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Key-value storage for secrets. Never backed by Isar.
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Android: values are encrypted with AES-GCM using a key wrapped by Android
/// Keystore (flutter_secure_storage 11.x defaults).
class FlutterSecretStore implements SecretStore {
  FlutterSecretStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage(aOptions: androidOptions);

  /// RSA-OAEP wrapped AES-GCM key in Android Keystore, no biometrics (the
  /// app must read its keys in background). If the stored data can no longer
  /// be decrypted (Keystore key lost), it is reset: the app then starts again
  /// like a new install instead of failing at every launch.
  static const AndroidOptions androidOptions = AndroidOptions(
    resetOnError: true,
    migrateOnAlgorithmChange: true,
    keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
    storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
  );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// For tests: nothing leaves memory.
class InMemorySecretStore implements SecretStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// The two secrets of the app: the Nostr secret key and the at-rest key
/// that encrypts message text in Isar.
class SecureKeyStore {
  SecureKeyStore(this._store);

  static const String nostrSecretKeyName = 'haha.nostr_secret_key';
  static const String atRestKeyName = 'haha.at_rest_key';
  static const int atRestKeyLength = 32;

  /// Every key this class writes, so [deleteAll] removes all of them.
  static const List<String> allKeyNames = <String>[nostrSecretKeyName, atRestKeyName];

  final SecretStore _store;

  /// 64-char hex secret key, or null when none is stored.
  Future<String?> readNostrSecretKey() => _store.read(nostrSecretKeyName);

  /// Throws [ArgumentError] when [hex] is not 64 hex characters.
  Future<void> writeNostrSecretKey(String hex) async {
    if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(hex)) {
      throw ArgumentError('Secret key must be 64 hex characters');
    }
    await _store.write(nostrSecretKeyName, hex.toLowerCase());
  }

  /// Returns the stored at-rest key, or creates one when it is missing or
  /// not a valid 32-byte key.
  Future<Uint8List> loadOrCreateAtRestKey() async {
    final stored = await _store.read(atRestKeyName);
    if (stored != null) {
      try {
        final key = base64.decode(stored);
        if (key.length == atRestKeyLength) return key;
      } on FormatException {
        // Fall through: replace the unusable value.
      }
    }
    return createNewAtRestKey();
  }

  /// Stores and returns a new random at-rest key (replaces the old one).
  Future<Uint8List> createNewAtRestKey() async {
    final key = randomAtRestKey();
    await _store.write(atRestKeyName, base64.encode(key));
    return key;
  }

  /// 32 bytes from [Random.secure].
  static Uint8List randomAtRestKey() {
    final random = Random.secure();
    final key = Uint8List(atRestKeyLength);
    for (var i = 0; i < key.length; i++) {
      key[i] = random.nextInt(256);
    }
    return key;
  }

  /// Deletes every secret of the app.
  Future<void> deleteAll() async {
    for (final name in allKeyNames) {
      await _store.delete(name);
    }
  }
}
