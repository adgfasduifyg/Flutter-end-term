import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/api.dart' show AEADParameters, KeyParameter;
import 'package:pointycastle/macs/poly1305.dart';
import 'package:pointycastle/stream/chacha20poly1305.dart';
import 'package:pointycastle/stream/chacha7539.dart';

import 'hex.dart';
import 'schnorr.dart';
import 'secp256k1.dart';

/// HaHa's own private-message cipher, "haha-v2" (28/11/2026). It replaces
/// standard NIP-44 inside every gift wrap and seal (`lib/nostr/nip59.dart`)
/// and protects the Double Ratchet messages inside them, so only HaHa apps
/// can read HaHa messages.
///
/// Why standard Nostr clients cannot read it:
/// 1. **Different key.** NIP-44 v2 takes `HKDF-extract(salt "nip44-v2",
///    shared x)`. HaHa expands the same ECDH secret with its own salt and
///    info (`haha-dm-v2`), so a NIP-44 client derives another key.
/// 2. **Different cipher and layout.** XChaCha20-Poly1305 with a 24-byte
///    random nonce instead of ChaCha20 + HMAC-SHA256.
///
/// **No fingerprint (v2).** v1 started every payload with the version byte
/// 0x48, so every HaHa wrap began with the same base64 letter and a relay
/// could spot HaHa users. In v2 the payload starts with the random nonce and
/// the version only lives inside the AEAD: it is part of the associated
/// data, so [decrypt] finds it by trying the versions it knows (only one
/// today). The whole payload looks like random bytes.
///
/// **Random padding (v2).** v1 padded to fixed blocks (256, 512, 1024,
/// 2048), so nearly every message gave a 2,089-byte wrap and the size still
/// told "short message". Now every message, whatever its length, gets
/// [minPaddingBytes] to [maxPaddingBytes] (256-4,096) random bytes of
/// padding, chosen uniformly at random each time. The plaintext is prefixed
/// by its length (4 bytes, big endian); the padding is inside the AEAD, so
/// it is authenticated too.
///
/// Payload (base64, standard alphabet with `=` padding):
/// `nonce (24) | ciphertext (4 + length + padding) | Poly1305 tag (16)`.
/// Associated data: `version | "haha-dm-v2"`.
class HahaCipher {
  HahaCipher._();

  /// Protocol version, only inside the associated data (never on the wire).
  static const int version = 2;

  /// Largest plaintext accepted by [encrypt], in UTF-8 bytes. A seal around
  /// the largest rumor (`GiftWrap.maxRumorJsonBytes`, 40 960 bytes) is about
  /// 61 KB, well under this.
  static const int maxPlaintextBytes = 120 * 1024;

  /// Random padding added to every message (bytes, inclusive).
  static const int minPaddingBytes = 256;
  static const int maxPaddingBytes = 4096;

  static const int _lengthPrefixBytes = 4;
  static const int _nonceBytes = 24;
  static const int _tagBytes = 16;

  /// Domain separation string: in the key derivation and in the AEAD's
  /// associated data. Changing it makes a new, incompatible protocol.
  static final Uint8List _domain = Uint8List.fromList(utf8.encode('haha-dm-v2'));
  static final Uint8List _keyInfo = Uint8List.fromList(utf8.encode('haha-dm-v2 conversation key'));
  static final Uint8List _aad = Uint8List.fromList(<int>[version, ..._domain]);

  static final Random _random = Random.secure();

  // Smallest payload: nonce + length + 1 byte + minimum padding + tag.
  static const int _minPayloadBytes =
      _nonceBytes + _lengthPrefixBytes + 1 + minPaddingBytes + _tagBytes;
  static const int _maxPayloadBytes =
      _nonceBytes + _lengthPrefixBytes + maxPlaintextBytes + maxPaddingBytes + _tagBytes;

  /// Shared key between [privateKeyHex] and [publicKeyHex] (32 bytes).
  /// Symmetric: conversationKey(a, B) == conversationKey(b, A).
  ///
  /// `HKDF-SHA256(ikm = x of ECDH(a, B), salt = "haha-dm-v2",
  /// info = "haha-dm-v2 conversation key", L = 32)`.
  ///
  /// Throws [ArgumentError] when the secret key is not a valid scalar or the
  /// public key is not a valid x-only key on the curve.
  static Uint8List conversationKey(String privateKeyHex, String publicKeyHex) {
    final shared = sharedX(privateKeyHex, publicKeyHex);
    final prk = _hmac(_domain, shared);
    // HKDF-expand with one block (L = 32 = SHA-256 output).
    return _hmac(prk, <int>[..._keyInfo, 1]);
  }

  /// The x coordinate of ECDH([privateKeyHex], [publicKeyHex]) (32 bytes),
  /// the raw input of every HaHa key derivation (also used by PQXDH and the
  /// Double Ratchet, `lib/nostr/crypto/ratchet.dart`).
  static Uint8List sharedX(String privateKeyHex, String publicKeyHex) {
    if (!Hex.isHex(privateKeyHex, 64)) throw ArgumentError('Invalid private key');
    if (!Hex.isHex(publicKeyHex, 64)) throw ArgumentError('Invalid public key');
    final d = BigInt.parse(privateKeyHex, radix: 16);
    if (!Secp256k1.isValidScalar(d)) throw ArgumentError('Invalid private key');
    final point = Secp256k1.liftX(BigInt.parse(publicKeyHex, radix: 16));
    if (point == null) throw ArgumentError('Invalid public key');
    final shared = Secp256k1.mul(point, d);
    if (shared.isInfinity) throw ArgumentError('Invalid shared point');
    return Uint8List.fromList(shared.xBytes);
  }

  /// Encrypts [plaintext] (1..[maxPlaintextBytes] UTF-8 bytes) with the
  /// [conversationKey]. [nonce] (24 bytes) and [paddingBytes] are only for
  /// test vectors; both are random otherwise.
  static String encrypt(
    String plaintext,
    Uint8List conversationKey, {
    Uint8List? nonce,
    int? paddingBytes,
  }) => base64.encode(
    encryptBytes(
      Uint8List.fromList(utf8.encode(plaintext)),
      conversationKey,
      nonce: nonce,
      paddingBytes: paddingBytes,
    ),
  );

  /// [encrypt] for binary data, returning raw bytes (no base64). [aad] adds
  /// associated data after the version and domain (the Double Ratchet puts
  /// its header there).
  static Uint8List encryptBytes(
    Uint8List plaintext,
    Uint8List key, {
    Uint8List? nonce,
    int? paddingBytes,
    List<int> aad = const <int>[],
  }) {
    if (key.length != 32) throw ArgumentError('Invalid conversation key length');
    if (plaintext.isEmpty || plaintext.length > maxPlaintextBytes) {
      throw ArgumentError('Plaintext must be 1..$maxPlaintextBytes bytes, got ${plaintext.length}');
    }
    final n = nonce ?? Schnorr.randomBytes(_nonceBytes);
    if (n.length != _nonceBytes) throw ArgumentError('Invalid nonce length');
    final pad =
        paddingBytes ?? (minPaddingBytes + _random.nextInt(maxPaddingBytes - minPaddingBytes + 1));
    if (pad < minPaddingBytes || pad > maxPaddingBytes) throw ArgumentError('Invalid padding size');
    final padded = Uint8List(_lengthPrefixBytes + plaintext.length + pad);
    ByteData.sublistView(padded).setUint32(0, plaintext.length);
    padded.setRange(_lengthPrefixBytes, _lengthPrefixBytes + plaintext.length, plaintext);
    // Random filler (inside the AEAD it is never seen anyway).
    for (var i = _lengthPrefixBytes + plaintext.length; i < padded.length; i++) {
      padded[i] = _random.nextInt(256);
    }
    final sealed = _xChaCha20Poly1305(true, key, n, padded, _aadWith(aad));
    return concatBytes(<List<int>>[n, sealed]);
  }

  /// Opens a payload made by [encrypt]. Throws [FormatException] on a bad
  /// size, a failed tag check (wrong key: the message is not for us, or not
  /// from HaHa) or bad padding.
  static String decrypt(String payload, Uint8List conversationKey) {
    final Uint8List data;
    try {
      data = base64.decode(payload);
    } on FormatException {
      throw const FormatException('Invalid HaHa payload base64');
    }
    final plain = decryptBytes(data, conversationKey);
    try {
      return utf8.decode(plain);
    } on FormatException {
      throw const FormatException('Invalid HaHa plaintext');
    }
  }

  /// [decrypt] for raw bytes from [encryptBytes] with the same [aad].
  static Uint8List decryptBytes(Uint8List data, Uint8List key, {List<int> aad = const <int>[]}) {
    if (key.length != 32) throw ArgumentError('Invalid conversation key length');
    if (data.length < _minPayloadBytes || data.length > _maxPayloadBytes) {
      throw const FormatException('Invalid HaHa payload size');
    }
    final nonce = Uint8List.sublistView(data, 0, _nonceBytes);
    final sealed = Uint8List.sublistView(data, _nonceBytes);
    final Uint8List padded;
    try {
      // Try-decrypt: the version is only in the associated data. HaHa knows
      // one version today; another would be tried here in turn.
      padded = _xChaCha20Poly1305(false, key, nonce, sealed, _aadWith(aad));
    } catch (_) {
      // pointycastle throws InvalidCipherTextException on a bad tag.
      throw const FormatException('Invalid HaHa payload tag');
    }
    return _unpad(padded);
  }

  /// Checks that the padding is within [minPaddingBytes]..[maxPaddingBytes]
  /// for the stated length.
  static Uint8List _unpad(Uint8List padded) {
    if (padded.length < _lengthPrefixBytes) throw const FormatException('Invalid HaHa padding');
    final len = ByteData.sublistView(padded).getUint32(0);
    final pad = padded.length - _lengthPrefixBytes - len;
    if (len == 0 || len > maxPlaintextBytes || pad < minPaddingBytes || pad > maxPaddingBytes) {
      throw const FormatException('Invalid HaHa padding');
    }
    return Uint8List.fromList(
      Uint8List.sublistView(padded, _lengthPrefixBytes, _lengthPrefixBytes + len),
    );
  }

  static Uint8List _aadWith(List<int> extra) =>
      extra.isEmpty ? _aad : Uint8List.fromList(<int>[..._aad, ...extra]);

  /// AEAD_XChaCha20_Poly1305 (draft-irtf-cfrg-xchacha-03): the subkey is
  /// HChaCha20(key, nonce[0..16]), then RFC 8439 ChaCha20-Poly1305 with
  /// the nonce `0x00000000 | nonce[16..24]`. Same construction as Tink's
  /// `XChaCha20Poly1305` used by bitchat. Encrypting returns ciphertext |
  /// tag; decrypting takes ciphertext | tag and throws when the tag is
  /// wrong.
  static Uint8List _xChaCha20Poly1305(
    bool encrypt,
    Uint8List key,
    Uint8List nonce,
    Uint8List input,
    Uint8List aad,
  ) {
    final subKey = hChaCha20(key, Uint8List.sublistView(nonce, 0, 16));
    final ietfNonce = Uint8List(12)..setRange(4, 12, nonce, 16);
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(encrypt, AEADParameters(KeyParameter(subKey), _tagBytes * 8, ietfNonce, aad));
    final out = Uint8List(aead.getOutputSize(input.length));
    var len = aead.processBytes(input, 0, input.length, out, 0);
    len += aead.doFinal(out, len);
    return Uint8List.sublistView(out, 0, len);
  }

  /// HChaCha20 (draft-irtf-cfrg-xchacha-03 section 2.2): the ChaCha20 block
  /// function on `constants | key | nonce16` without the final addition,
  /// returning words 0-3 and 12-15 (32 bytes, little endian).
  static Uint8List hChaCha20(Uint8List key, Uint8List nonce16) {
    if (key.length != 32 || nonce16.length != 16) throw ArgumentError('Invalid HChaCha20 input');
    final keyWords = ByteData.sublistView(key);
    final nonceWords = ByteData.sublistView(nonce16);
    final s = List<int>.filled(16, 0);
    // "expand 32-byte k"
    s[0] = 0x61707865;
    s[1] = 0x3320646e;
    s[2] = 0x79622d32;
    s[3] = 0x6b206574;
    for (var i = 0; i < 8; i++) {
      s[4 + i] = keyWords.getUint32(i * 4, Endian.little);
    }
    for (var i = 0; i < 4; i++) {
      s[12 + i] = nonceWords.getUint32(i * 4, Endian.little);
    }
    for (var round = 0; round < 10; round++) {
      // Column round.
      _quarterRound(s, 0, 4, 8, 12);
      _quarterRound(s, 1, 5, 9, 13);
      _quarterRound(s, 2, 6, 10, 14);
      _quarterRound(s, 3, 7, 11, 15);
      // Diagonal round.
      _quarterRound(s, 0, 5, 10, 15);
      _quarterRound(s, 1, 6, 11, 12);
      _quarterRound(s, 2, 7, 8, 13);
      _quarterRound(s, 3, 4, 9, 14);
    }
    final out = Uint8List(32);
    final view = ByteData.sublistView(out);
    for (var i = 0; i < 4; i++) {
      view.setUint32(i * 4, s[i], Endian.little);
      view.setUint32(16 + i * 4, s[12 + i], Endian.little);
    }
    return out;
  }

  static void _quarterRound(List<int> s, int a, int b, int c, int d) {
    s[a] = (s[a] + s[b]) & 0xffffffff;
    s[d] = _rotl(s[d] ^ s[a], 16);
    s[c] = (s[c] + s[d]) & 0xffffffff;
    s[b] = _rotl(s[b] ^ s[c], 12);
    s[a] = (s[a] + s[b]) & 0xffffffff;
    s[d] = _rotl(s[d] ^ s[a], 8);
    s[c] = (s[c] + s[d]) & 0xffffffff;
    s[b] = _rotl(s[b] ^ s[c], 7);
  }

  static int _rotl(int v, int n) => ((v << n) | (v >> (32 - n))) & 0xffffffff;

  static Uint8List _hmac(List<int> key, List<int> data) =>
      Uint8List.fromList(Hmac(sha256, key).convert(data).bytes);
}
