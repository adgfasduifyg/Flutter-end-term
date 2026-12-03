import 'dart:math';

import 'crypto/hex.dart';
import 'crypto/schnorr.dart';
import 'crypto/secp256k1.dart';

/// A secp256k1 key pair in Nostr (BIP-340, x-only public key) format.
class NostrKeyPair {
  const NostrKeyPair._(this.privateKeyHex, this.publicKeyHex);

  /// 64-char lowercase hex secret key. Never log or show it.
  final String privateKeyHex;

  /// 64-char lowercase hex x-only public key.
  final String publicKeyHex;

  /// New random key pair from a cryptographically secure generator.
  /// [random] is only for tests; it defaults to [Random.secure].
  factory NostrKeyPair.generate({Random? random}) {
    final rng = random ?? Random.secure();
    while (true) {
      // Retry the (astronomically rare) values 0 and >= n.
      final d = bytesToBigInt(Schnorr.randomBytes(32, rng));
      if (Secp256k1.isValidScalar(d)) return NostrKeyPair._fromScalar(d);
    }
  }

  /// Throws [ArgumentError] when the key is not a valid secp256k1 scalar.
  factory NostrKeyPair.fromPrivateKey(String privateKeyHex) {
    if (!Hex.isHex(privateKeyHex, 64)) {
      throw ArgumentError('Private key must be 64 hex characters');
    }
    final d = BigInt.parse(privateKeyHex, radix: 16);
    if (!Secp256k1.isValidScalar(d)) throw ArgumentError('Private key out of range');
    return NostrKeyPair._fromScalar(d);
  }

  factory NostrKeyPair._fromScalar(BigInt d) {
    final pub = Secp256k1.mulBase(d);
    return NostrKeyPair._(
      d.toRadixString(16).padLeft(64, '0'),
      pub.x.toRadixString(16).padLeft(64, '0'),
    );
  }

  /// Never prints the secret key.
  @override
  String toString() => 'NostrKeyPair($publicKeyHex)';
}

/// True for a 64-char lowercase hex string that is a valid x-only public key
/// on the curve (BIP-340 lift_x succeeds). Uppercase hex is rejected: Haha
/// stores and compares keys in lowercase (use `Nip19.parsePublicKey` for
/// user input).
bool isValidPublicKeyHex(String hex) {
  if (!Hex.isLowercase(hex, 64)) return false;
  return Secp256k1.liftX(BigInt.parse(hex, radix: 16)) != null;
}
