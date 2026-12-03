import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:isar_community/isar.dart';

import '../../core/utils/display_name.dart';
import '../../domain/services.dart';
import '../../nostr/keys.dart';
import '../../nostr/nip19.dart';
import '../local/at_rest_cipher.dart';
import '../local/isar_database.dart';
import '../local/secure_key_store.dart';

/// [IdentityService] with the secret key in [SecureKeyStore] only (never in
/// Isar, never logged) and the nickname in `AppSettings.nickname`.
class IdentityRepository implements IdentityService {
  IdentityRepository._(this._keys, this._isar, this._cipher, this._keyPair, String? nickname)
    : _nickname = ValueNotifier<String?>(nickname);

  /// Longest nickname, in visible characters (same as the text field limit).
  static const int maxNicknameLength = 32;

  /// Reads the stored key. A key that cannot be read or is not a valid
  /// secp256k1 secret key counts as no identity.
  static Future<IdentityRepository> load({
    required SecureKeyStore keys,
    required Isar isar,
    required AtRestCipher cipher,
  }) async {
    final private = await IsarDatabase.readPrivate(isar, cipher);
    return IdentityRepository._(keys, isar, cipher, await _readKeyPair(keys), private.nickname);
  }

  final SecureKeyStore _keys;
  final Isar _isar;
  final AtRestCipher _cipher;
  NostrKeyPair? _keyPair;
  final ValueNotifier<String?> _nickname;
  Future<void>? _creating;

  /// The key pair for signing and decrypting, or null without identity.
  NostrKeyPair? get keyPair => _keyPair;

  @override
  bool get hasIdentity => _keyPair != null;

  @override
  Future<void> createIdentityIfMissing() {
    if (_keyPair != null) return Future<void>.value();
    // Two quick calls must not create two different keys.
    return _creating ??= _create().whenComplete(() => _creating = null);
  }

  Future<void> _create() async {
    final generated = NostrKeyPair.generate();
    // Sync state left in the database belongs to a lost key (secure storage
    // reset by the system): the new key must publish its own inbox relay
    // list (kind 10050) and read its inbox from the start.
    await IsarDatabase.updateSettings(_isar, (s) {
      s
        ..inboxRelayListPublished = false
        ..lastInboxSyncAt = 0;
    });
    await _keys.writeNostrSecretKey(generated.privateKeyHex);
    _keyPair = generated;
  }

  /// Throws [StateError] when there is no identity.
  @override
  String get publicKeyHex {
    final keys = _keyPair;
    if (keys == null) throw StateError('No identity');
    return keys.publicKeyHex;
  }

  /// Throws [StateError] when there is no identity.
  @override
  String get npub => Nip19.encodeNpub(publicKeyHex);

  /// Throws [StateError] when there is no identity.
  @override
  String get anonName => anonNameFor(publicKeyHex);

  @override
  ValueListenable<String?> get nickname => _nickname;

  /// Trims [nickname] and keeps at most [maxNicknameLength] characters; an
  /// empty value removes it (the anonymous name is used again).
  @override
  Future<void> setNickname(String? nickname) async {
    final value = normalizeNickname(nickname);
    if (await IsarDatabase.updatePrivate(_isar, _cipher, (s) => s.nickname = value)) {
      _nickname.value = value;
    }
  }

  static String? normalizeNickname(String? nickname) {
    final trimmed = nickname?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final chars = trimmed.characters;
    if (chars.length <= maxNicknameLength) return trimmed;
    return chars.take(maxNicknameLength).toString().trimRight();
  }

  /// Forgets the in-memory identity after a wipe (storage is cleared by the
  /// wiper).
  Future<void> forget() async {
    _keyPair = null;
    _nickname.value = null;
  }

  static Future<NostrKeyPair?> _readKeyPair(SecureKeyStore keys) async {
    try {
      final hex = await keys.readNostrSecretKey();
      if (hex == null) return null;
      return NostrKeyPair.fromPrivateKey(hex);
    } catch (_) {
      // Unreadable storage or invalid key: treated as no identity.
      return null;
    }
  }
}
