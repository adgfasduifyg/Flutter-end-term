import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:pointycastle/export.dart';

/// Encrypts text before it is written to Isar (which has no encryption of
/// its own). AES-256-GCM with a random 32-byte key kept in secure storage.
///
/// Format: version byte (1) | 12-byte random nonce | ciphertext | 16-byte tag.
class AtRestCipher {
  AtRestCipher(Uint8List key) : _key = _checkedKey(key);

  static const int version = 1;
  static const int keyLength = 32;
  static const int nonceLength = 12;
  static const int tagLength = 16;

  /// Smallest valid payload: header and tag around an empty text.
  static const int minLength = 1 + nonceLength + tagLength;

  Uint8List _key;
  int _keyVersion = 0;
  final Random _random = Random.secure();

  /// Changes every time the key is replaced, so decrypted texts kept in
  /// memory can be dropped.
  int get keyVersion => _keyVersion;

  Uint8List encryptText(String text) {
    final nonce = Uint8List(nonceLength);
    for (var i = 0; i < nonceLength; i++) {
      nonce[i] = _random.nextInt(256);
    }
    final sealed = _cipher(true, nonce).process(Uint8List.fromList(utf8.encode(text)));
    final out = Uint8List(1 + nonceLength + sealed.length);
    out[0] = version;
    out.setRange(1, 1 + nonceLength, nonce);
    out.setRange(1 + nonceLength, out.length, sealed);
    return out;
  }

  /// Throws [FormatException] when [data] is malformed, was encrypted with
  /// another key or was changed.
  String decryptText(List<int> data) {
    if (data.length < minLength) throw const FormatException('Ciphertext too short');
    if (data[0] != version) throw const FormatException('Unknown ciphertext version');
    try {
      final bytes = data is Uint8List ? data : Uint8List.fromList(data);
      final nonce = Uint8List.sublistView(bytes, 1, 1 + nonceLength);
      final sealed = Uint8List.sublistView(bytes, 1 + nonceLength);
      final plain = _cipher(false, nonce).process(sealed);
      return utf8.decode(plain);
    } catch (_) {
      // Wrong key, changed bytes or invalid UTF-8: never leak details.
      throw const FormatException('Cannot decrypt');
    }
  }

  /// 28/11/2026: keyed hash of [value] (hex, 64 characters) for looking rows
  /// up without storing [value] itself: HMAC-SHA256 under a key derived
  /// from the at-rest key with the purpose [purpose]. Without the at-rest
  /// key it tells nothing (not even that two databases hold the same value).
  String blindIndex(String purpose, String value) {
    final hmac = _blindKeys[purpose] ??= crypto.Hmac(
      crypto.sha256,
      crypto.Hmac(crypto.sha256, _key).convert(utf8.encode('haha-blind-index-v1|$purpose')).bytes,
    );
    return hmac.convert(utf8.encode(value)).toString();
  }

  final Map<String, crypto.Hmac> _blindKeys = <String, crypto.Hmac>{};

  /// Most sealed rows kept decrypted by [openJson].
  static const int openCacheSize = 20000;
  final Map<String, Map<String, dynamic>> _opened = <String, Map<String, dynamic>>{};

  /// 28/11/2026: the JSON object sealed in [data] by `sealed_rows.dart`, or
  /// null when [data] is null or cannot be read. Results are cached by
  /// ciphertext (a row read again unchanged is not decrypted again); the
  /// caller must not change the returned map.
  Map<String, dynamic>? openJson(List<int>? data) {
    if (data == null) return null;
    final cacheKey = String.fromCharCodes(data);
    final cached = _opened[cacheKey];
    if (cached != null) return cached;
    try {
      final json = jsonDecode(decryptText(data));
      if (json is! Map<String, dynamic>) return null;
      if (_opened.length >= openCacheSize) _opened.clear();
      _opened[cacheKey] = json;
      return json;
    } catch (_) {
      return null;
    }
  }

  /// Switches to a new key (after a wipe). Old ciphertext becomes unreadable.
  void replaceKey(Uint8List key) {
    _key = _checkedKey(key);
    _keyVersion++;
    _blindKeys.clear();
    _opened.clear();
  }

  GCMBlockCipher _cipher(bool encrypt, Uint8List nonce) {
    return GCMBlockCipher(AESEngine())
      ..init(encrypt, AEADParameters(KeyParameter(_key), tagLength * 8, nonce, Uint8List(0)));
  }

  static Uint8List _checkedKey(Uint8List key) {
    if (key.length != keyLength) throw ArgumentError('At-rest key must be 32 bytes');
    return Uint8List.fromList(key);
  }
}
