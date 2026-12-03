import 'dart:convert';
import 'dart:typed_data';

import 'crypto/hex.dart';
import 'keys.dart';

/// NIP-19 bech32 encodings (npub, nsec, nprofile).
class Nip19 {
  Nip19._();

  static const String _npub = 'npub';
  static const String _nsec = 'nsec';
  static const String _nprofile = 'nprofile';

  /// Throws [ArgumentError] when [publicKeyHex] is not 64 hex characters.
  static String encodeNpub(String publicKeyHex) => _encodeKey(_npub, publicKeyHex);

  /// Throws [FormatException] on a bad checksum, wrong prefix or length.
  /// Returns lowercase hex. Does not check that the key is on the curve
  /// (see [parsePublicKey]).
  static String decodeNpub(String npub) => _decodeKey(_npub, npub);

  /// Throws [ArgumentError] when [privateKeyHex] is not 64 hex characters.
  static String encodeNsec(String privateKeyHex) => _encodeKey(_nsec, privateKeyHex);

  /// Throws [FormatException] on a bad checksum, wrong prefix or length.
  /// Returns lowercase hex.
  static String decodeNsec(String nsec) => _decodeKey(_nsec, nsec);

  /// `nprofile1...` with the public key and optional relay hints.
  static String encodeNprofile(String publicKeyHex, {List<String> relays = const <String>[]}) {
    if (!Hex.isHex(publicKeyHex, 64)) throw ArgumentError('Public key must be 64 hex characters');
    final tlv = BytesBuilder()
      ..addByte(0)
      ..addByte(32)
      ..add(Hex.decode(publicKeyHex));
    for (final relay in relays) {
      final bytes = utf8.encode(relay);
      if (bytes.length > 255) throw ArgumentError('Relay URL too long');
      tlv
        ..addByte(1)
        ..addByte(bytes.length)
        ..add(bytes);
    }
    return _Bech32.encode(_nprofile, _Bech32.toWords(tlv.toBytes()));
  }

  /// Decodes an `nprofile1...`: TLV type 0 is the 32-byte public key, type 1
  /// a relay hint; unknown types are skipped. Throws [FormatException].
  static ({String pubkey, List<String> relays}) decodeNprofile(String nprofile) {
    final decoded = _Bech32.decode(nprofile);
    if (decoded.hrp != _nprofile) throw const FormatException('Not an nprofile');
    final data = _Bech32.fromWords(decoded.words);
    String? pubkey;
    final relays = <String>[];
    var i = 0;
    while (i < data.length) {
      if (i + 2 > data.length) throw const FormatException('Truncated TLV');
      final type = data[i];
      final length = data[i + 1];
      final start = i + 2;
      final end = start + length;
      if (end > data.length) throw const FormatException('Truncated TLV');
      final value = Uint8List.sublistView(data, start, end);
      if (type == 0 && pubkey == null) {
        if (length != 32) throw const FormatException('Invalid nprofile public key length');
        pubkey = Hex.encode(value);
      } else if (type == 1) {
        relays.add(utf8.decode(value, allowMalformed: true));
      }
      i = end;
    }
    if (pubkey == null) throw const FormatException('nprofile without public key');
    return (pubkey: pubkey, relays: relays);
  }

  /// Accepts what a user may paste to start a chat: `npub1...`,
  /// `nprofile1...`, `nostr:npub1...`, `nostr:nprofile1...` or 64-char hex,
  /// with surrounding spaces. Returns the lowercase hex public key, or null
  /// when the input is not a valid public key. Never throws.
  static String? parsePublicKey(String input) {
    try {
      var s = input.trim();
      if (s.length > 6 && s.substring(0, 6).toLowerCase() == 'nostr:') {
        s = s.substring(6).trim();
      }
      final lower = s.toLowerCase();
      String? hex;
      if (lower.startsWith('npub1')) {
        hex = decodeNpub(s);
      } else if (lower.startsWith('nprofile1')) {
        hex = decodeNprofile(s).pubkey;
      } else if (Hex.isHex(s, 64)) {
        hex = lower;
      }
      if (hex == null || !isValidPublicKeyHex(hex)) return null;
      return hex;
    } catch (_) {
      return null;
    }
  }

  /// Short form for display, e.g. "npub1q8x4k…haha7f3a" (first 10 and last
  /// 8 characters).
  static String shortNpub(String npub) {
    if (npub.length <= 19) return npub;
    return '${npub.substring(0, 10)}…${npub.substring(npub.length - 8)}';
  }

  static String _encodeKey(String hrp, String hex) {
    if (!Hex.isHex(hex, 64)) throw ArgumentError('Key must be 64 hex characters');
    return _Bech32.encode(hrp, _Bech32.toWords(Hex.decode(hex)));
  }

  static String _decodeKey(String hrp, String input) {
    final decoded = _Bech32.decode(input);
    if (decoded.hrp != hrp) throw FormatException('Expected $hrp, got ${decoded.hrp}');
    final data = _Bech32.fromWords(decoded.words);
    if (data.length != 32) throw const FormatException('Key must be 32 bytes');
    return Hex.encode(data);
  }
}

/// Bech32 (BIP-173, not bech32m) as used by NIP-19.
class _Bech32 {
  _Bech32._();

  static const String _charset = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
  static const List<int> _generator = <int>[
    0x3b6a57b2,
    0x26508e6d,
    0x1ea119fa,
    0x3d4233dd,
    0x2a1462b3,
  ];

  /// NIP-19 suggests 5000 characters instead of the BIP-173 limit of 90.
  static const int _maxLength = 5000;

  static String encode(String hrp, List<int> words) {
    final checksum = _createChecksum(hrp, words);
    final out = StringBuffer('${hrp}1');
    for (final w in [...words, ...checksum]) {
      out.write(_charset[w]);
    }
    return out.toString();
  }

  static ({String hrp, List<int> words}) decode(String input) {
    if (input.length < 8 || input.length > _maxLength) {
      throw const FormatException('Invalid bech32 length');
    }
    var hasLower = false;
    var hasUpper = false;
    for (var i = 0; i < input.length; i++) {
      final c = input.codeUnitAt(i);
      if (c < 33 || c > 126) throw const FormatException('Invalid bech32 character');
      if (c >= 0x61 && c <= 0x7a) hasLower = true;
      if (c >= 0x41 && c <= 0x5a) hasUpper = true;
    }
    if (hasLower && hasUpper) throw const FormatException('Mixed-case bech32');
    final s = input.toLowerCase();
    final sep = s.lastIndexOf('1');
    if (sep < 1 || sep + 7 > s.length) throw const FormatException('Invalid bech32 separator');
    final hrp = s.substring(0, sep);
    final words = <int>[];
    for (var i = sep + 1; i < s.length; i++) {
      final w = _charset.indexOf(s[i]);
      if (w < 0) throw const FormatException('Invalid bech32 character');
      words.add(w);
    }
    if (_polymod([..._hrpExpand(hrp), ...words]) != 1) {
      throw const FormatException('Invalid bech32 checksum');
    }
    return (hrp: hrp, words: words.sublist(0, words.length - 6));
  }

  static List<int> toWords(List<int> bytes) => _convertBits(bytes, 8, 5, pad: true);

  static Uint8List fromWords(List<int> words) =>
      Uint8List.fromList(_convertBits(words, 5, 8, pad: false));

  static List<int> _convertBits(List<int> data, int from, int to, {required bool pad}) {
    var acc = 0;
    var bits = 0;
    final out = <int>[];
    final maxValue = (1 << to) - 1;
    final maxAcc = (1 << (from + to - 1)) - 1;
    for (final value in data) {
      if (value < 0 || (value >> from) != 0) throw const FormatException('Invalid bech32 data');
      acc = ((acc << from) | value) & maxAcc;
      bits += from;
      while (bits >= to) {
        bits -= to;
        out.add((acc >> bits) & maxValue);
      }
    }
    if (pad) {
      if (bits > 0) out.add((acc << (to - bits)) & maxValue);
    } else if (bits >= from || ((acc << (to - bits)) & maxValue) != 0) {
      throw const FormatException('Invalid bech32 padding');
    }
    return out;
  }

  static List<int> _hrpExpand(String hrp) => <int>[
    for (final c in hrp.codeUnits) c >> 5,
    0,
    for (final c in hrp.codeUnits) c & 31,
  ];

  static int _polymod(List<int> values) {
    var chk = 1;
    for (final v in values) {
      final top = chk >> 25;
      chk = ((chk & 0x1ffffff) << 5) ^ v;
      for (var i = 0; i < 5; i++) {
        if (((top >> i) & 1) == 1) chk ^= _generator[i];
      }
    }
    return chk;
  }

  static List<int> _createChecksum(String hrp, List<int> words) {
    final mod = _polymod([..._hrpExpand(hrp), ...words, 0, 0, 0, 0, 0, 0]) ^ 1;
    return <int>[for (var i = 0; i < 6; i++) (mod >> (5 * (5 - i))) & 31];
  }
}
