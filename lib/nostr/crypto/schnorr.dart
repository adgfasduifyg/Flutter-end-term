import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'hex.dart';
import 'secp256k1.dart';

/// BIP-340 Schnorr signatures over secp256k1 (x-only public keys).
///
/// Messages may have any length (Nostr signs the 32-byte event id). The output
/// matches package bip340 for 32-byte messages (checked in the tests); this
/// implementation exists because that package only takes 32-byte messages
/// and is 10 to 25 times slower (affine point arithmetic).
class Schnorr {
  Schnorr._();

  static final Random _secureRandom = Random.secure();

  /// 32-byte x-only public key of [secretKey]. Throws [ArgumentError] when
  /// the key is not a 32-byte scalar in [1, n-1].
  static Uint8List publicKey(List<int> secretKey) {
    final d = _secretScalar(secretKey);
    return Uint8List.fromList(Secp256k1.mulBase(d).xBytes);
  }

  /// 64-byte signature of [message] with [secretKey]. [auxRand] (32 bytes)
  /// defaults to fresh random bytes; pass it only for test vectors.
  static Uint8List sign(List<int> message, List<int> secretKey, {List<int>? auxRand}) {
    final aux = auxRand ?? randomBytes(32);
    if (aux.length != 32) throw ArgumentError('auxRand must be 32 bytes');
    final d0 = _secretScalar(secretKey);
    final pubPoint = Secp256k1.mulBase(d0);
    final d = pubPoint.hasEvenY ? d0 : Secp256k1.n - d0;
    final px = pubPoint.xBytes;

    final auxHash = taggedHash('BIP0340/aux', aux);
    final dBytes = bigIntToBytes(d);
    final t = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      t[i] = dBytes[i] ^ auxHash[i];
    }
    final rand = taggedHash('BIP0340/nonce', concatBytes([t, px, message]));
    final k0 = bytesToBigInt(rand) % Secp256k1.n;
    if (k0.sign == 0) throw StateError('Schnorr nonce is zero');
    final rPoint = Secp256k1.mulBase(k0);
    final k = rPoint.hasEvenY ? k0 : Secp256k1.n - k0;
    final rx = rPoint.xBytes;
    final e =
        bytesToBigInt(taggedHash('BIP0340/challenge', concatBytes([rx, px, message]))) %
        Secp256k1.n;
    final s = (k + e * d) % Secp256k1.n;
    return concatBytes([rx, bigIntToBytes(s)]);
  }

  /// True when [signature] is a valid signature of [message] by the x-only
  /// [publicKey]. Never throws.
  static bool verify(List<int> message, List<int> publicKey, List<int> signature) {
    try {
      if (publicKey.length != 32 || signature.length != 64) return false;
      final point = Secp256k1.liftX(bytesToBigInt(publicKey));
      if (point == null) return false;
      final rBytes = signature.sublist(0, 32);
      final r = bytesToBigInt(rBytes);
      final s = bytesToBigInt(signature.sublist(32, 64));
      if (r >= Secp256k1.p || s >= Secp256k1.n) return false;
      final e =
          bytesToBigInt(
            taggedHash('BIP0340/challenge', concatBytes([rBytes, publicKey, message])),
          ) %
          Secp256k1.n;
      // R = s*G - e*P
      final rPoint = Secp256k1.mulBaseAdd(s, point, (Secp256k1.n - e) % Secp256k1.n);
      if (rPoint.isInfinity || !rPoint.hasEvenY) return false;
      return rPoint.x == r;
    } catch (_) {
      return false;
    }
  }

  /// Hex convenience for [sign]: 128-char lowercase hex signature.
  static String signHex(String messageHex, String secretKeyHex, {List<int>? auxRand}) =>
      Hex.encode(sign(Hex.decode(messageHex), Hex.decode(secretKeyHex), auxRand: auxRand));

  /// Hex convenience for [verify]. Never throws.
  static bool verifyHex(String messageHex, String publicKeyHex, String signatureHex) {
    try {
      return verify(Hex.decode(messageHex), Hex.decode(publicKeyHex), Hex.decode(signatureHex));
    } catch (_) {
      return false;
    }
  }

  /// sha256(sha256(tag) || sha256(tag) || data).
  static Uint8List taggedHash(String tag, List<int> data) {
    final prefix = _tagPrefixes.putIfAbsent(tag, () {
      final h = sha256.convert(utf8.encode(tag)).bytes;
      return concatBytes([h, h]);
    });
    return Uint8List.fromList(sha256.convert(concatBytes([prefix, data])).bytes);
  }

  static final Map<String, Uint8List> _tagPrefixes = <String, Uint8List>{};

  /// [length] bytes from a cryptographically secure generator.
  static Uint8List randomBytes(int length, [Random? random]) {
    final rng = random ?? _secureRandom;
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = rng.nextInt(256);
    }
    return out;
  }

  static BigInt _secretScalar(List<int> secretKey) {
    if (secretKey.length != 32) throw ArgumentError('Secret key must be 32 bytes');
    final d = bytesToBigInt(secretKey);
    if (!Secp256k1.isValidScalar(d)) throw ArgumentError('Secret key out of range');
    return d;
  }
}
