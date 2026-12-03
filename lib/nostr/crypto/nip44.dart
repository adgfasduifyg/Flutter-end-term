import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/api.dart' show KeyParameter, ParametersWithIV;
import 'package:pointycastle/stream/chacha7539.dart';

import 'hex.dart';
import 'schnorr.dart';
import 'secp256k1.dart';

/// NIP-44 version 2 encryption (secp256k1 ECDH + HKDF + ChaCha20 + HMAC-SHA256).
///
/// Plaintexts are limited to 1..65535 UTF-8 bytes (2-byte length prefix).
class Nip44 {
  Nip44._();

  /// Largest plaintext accepted by [encrypt], in UTF-8 bytes.
  static const int maxPlaintextBytes = 65535;

  static const int _version = 2;
  static final Uint8List _salt = Uint8List.fromList(utf8.encode('nip44-v2'));

  // Raw payload: version (1) + nonce (32) + prefix (2) + padded (32..65536) + mac (32).
  static const int _minPayloadBytes = 99;
  static const int _maxPayloadBytes = 65603;
  static const int _minPayloadChars = 132;
  static const int _maxPayloadChars = 87472;

  /// Shared conversation key between [privateKeyHex] and [publicKeyHex].
  /// Symmetric: conversationKey(a, B) == conversationKey(b, A).
  /// Throws [ArgumentError] when the secret key is not a valid scalar or the
  /// public key is not a valid x-only key on the curve.
  static Uint8List conversationKey(String privateKeyHex, String publicKeyHex) {
    if (!Hex.isHex(privateKeyHex, 64)) throw ArgumentError('Invalid private key');
    if (!Hex.isHex(publicKeyHex, 64)) throw ArgumentError('Invalid public key');
    final d = BigInt.parse(privateKeyHex, radix: 16);
    if (!Secp256k1.isValidScalar(d)) throw ArgumentError('Invalid private key');
    final point = Secp256k1.liftX(BigInt.parse(publicKeyHex, radix: 16));
    if (point == null) throw ArgumentError('Invalid public key');
    final shared = Secp256k1.mul(point, d);
    if (shared.isInfinity) throw ArgumentError('Invalid shared point');
    // HKDF-extract(salt, IKM = unhashed shared x).
    return _hmac(_salt, shared.xBytes);
  }

  /// Base64 payload. [nonce] (32 bytes) is only for test vectors; normally random.
  /// Throws [ArgumentError] when the plaintext is empty or longer than
  /// [maxPlaintextBytes] UTF-8 bytes, or a key/nonce has the wrong length.
  static String encrypt(String plaintext, Uint8List conversationKey, {Uint8List? nonce}) {
    final n = nonce ?? Schnorr.randomBytes(32);
    final keys = messageKeys(conversationKey, n);
    final padded = _pad(plaintext);
    final ciphertext = _chacha20(keys.chachaKey, keys.chachaNonce, padded);
    final mac = _hmac(keys.hmacKey, concatBytes([n, ciphertext]));
    return base64.encode(
      concatBytes([
        [_version],
        n,
        ciphertext,
        mac,
      ]),
    );
  }

  /// Throws [FormatException] on a bad version, MAC, padding or length.
  static String decrypt(String payload, Uint8List conversationKey) {
    if (conversationKey.length != 32) throw ArgumentError('Invalid conversation key length');
    if (payload.isEmpty || payload.startsWith('#')) {
      throw const FormatException('Unknown NIP-44 version');
    }
    if (payload.length < _minPayloadChars || payload.length > _maxPayloadChars) {
      throw const FormatException('Invalid NIP-44 payload size');
    }
    if (!_isStrictBase64(payload)) throw const FormatException('Invalid NIP-44 base64');
    final data = base64.decode(payload);
    if (data.length < _minPayloadBytes || data.length > _maxPayloadBytes) {
      throw const FormatException('Invalid NIP-44 data size');
    }
    if (data[0] != _version) throw FormatException('Unknown NIP-44 version ${data[0]}');
    final nonce = Uint8List.sublistView(data, 1, 33);
    final ciphertext = Uint8List.sublistView(data, 33, data.length - 32);
    final mac = Uint8List.sublistView(data, data.length - 32);
    final keys = messageKeys(conversationKey, nonce);
    final expectedMac = _hmac(keys.hmacKey, concatBytes([nonce, ciphertext]));
    if (!_constantTimeEquals(expectedMac, mac)) throw const FormatException('Invalid NIP-44 MAC');
    final padded = _chacha20(keys.chachaKey, keys.chachaNonce, ciphertext);
    return _unpad(padded);
  }

  /// Per-message keys: HKDF-expand(conversationKey, info = nonce, L = 76).
  static ({Uint8List chachaKey, Uint8List chachaNonce, Uint8List hmacKey}) messageKeys(
    Uint8List conversationKey,
    Uint8List nonce,
  ) {
    if (conversationKey.length != 32) throw ArgumentError('Invalid conversation key length');
    if (nonce.length != 32) throw ArgumentError('Invalid nonce length');
    final okm = BytesBuilder(copy: false);
    var previous = Uint8List(0);
    for (var counter = 1; okm.length < 76; counter++) {
      previous = _hmac(
        conversationKey,
        concatBytes([
          previous,
          nonce,
          [counter],
        ]),
      );
      okm.add(previous);
    }
    final keys = okm.toBytes();
    return (
      chachaKey: Uint8List.fromList(keys.sublist(0, 32)),
      chachaNonce: Uint8List.fromList(keys.sublist(32, 44)),
      hmacKey: Uint8List.fromList(keys.sublist(44, 76)),
    );
  }

  /// Padded length for an unpadded plaintext of [unpaddedLen] bytes.
  static int calcPaddedLen(int unpaddedLen) {
    if (unpaddedLen <= 0) throw ArgumentError('Invalid plaintext length');
    if (unpaddedLen <= 32) return 32;
    final nextPower = 1 << ((unpaddedLen - 1).bitLength);
    final chunk = nextPower <= 256 ? 32 : nextPower ~/ 8;
    return chunk * (((unpaddedLen - 1) ~/ chunk) + 1);
  }

  static Uint8List _pad(String plaintext) {
    final unpadded = utf8.encode(plaintext);
    final len = unpadded.length;
    if (len < 1 || len > maxPlaintextBytes) {
      throw ArgumentError('Plaintext must be 1..$maxPlaintextBytes UTF-8 bytes, got $len');
    }
    final out = Uint8List(2 + calcPaddedLen(len));
    out[0] = len >> 8;
    out[1] = len & 0xff;
    out.setRange(2, 2 + len, unpadded);
    return out;
  }

  static String _unpad(Uint8List padded) {
    if (padded.length < 2) throw const FormatException('Invalid NIP-44 padding');
    final len = (padded[0] << 8) | padded[1];
    if (len == 0 || 2 + len > padded.length || padded.length != 2 + calcPaddedLen(len)) {
      throw const FormatException('Invalid NIP-44 padding');
    }
    return utf8.decode(Uint8List.sublistView(padded, 2, 2 + len));
  }

  static Uint8List _chacha20(Uint8List key, Uint8List nonce, Uint8List data) {
    final engine = ChaCha7539Engine()
      ..init(true, ParametersWithIV<KeyParameter>(KeyParameter(key), nonce));
    return engine.process(data);
  }

  static Uint8List _hmac(List<int> key, List<int> data) =>
      Uint8List.fromList(Hmac(sha256, key).convert(data).bytes);

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// Standard alphabet, padded, length a multiple of 4 (RFC 4648).
  static bool _isStrictBase64(String s) {
    if (s.length % 4 != 0) return false;
    for (var i = 0; i < s.length; i++) {
      final c = s.codeUnitAt(i);
      final ok =
          (c >= 0x41 && c <= 0x5a) || // A-Z
          (c >= 0x61 && c <= 0x7a) || // a-z
          (c >= 0x30 && c <= 0x39) || // 0-9
          c == 0x2b || // +
          c == 0x2f || // /
          (c == 0x3d && i >= s.length - 2 && (i == s.length - 1 || s.codeUnitAt(i + 1) == 0x3d));
      if (!ok) return false;
    }
    return true;
  }
}
