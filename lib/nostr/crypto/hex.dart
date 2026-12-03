import 'dart:typed_data';

/// Hex and big-endian integer helpers shared by the Nostr crypto code.
class Hex {
  Hex._();

  static const String _digits = '0123456789abcdef';

  /// Lowercase hex of [bytes].
  static String encode(List<int> bytes) {
    final out = StringBuffer();
    for (final b in bytes) {
      out
        ..write(_digits[(b >> 4) & 0x0f])
        ..write(_digits[b & 0x0f]);
    }
    return out.toString();
  }

  /// Decodes hex in any case. Throws [FormatException] on odd length or a
  /// non-hex character.
  static Uint8List decode(String hex) {
    if (hex.length.isOdd) throw const FormatException('Hex string has an odd length');
    final out = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      final hi = _nibble(hex.codeUnitAt(2 * i));
      final lo = _nibble(hex.codeUnitAt(2 * i + 1));
      if (hi < 0 || lo < 0) throw const FormatException('Invalid hex character');
      out[i] = (hi << 4) | lo;
    }
    return out;
  }

  /// True when [s] has exactly [length] characters, all lowercase hex.
  static bool isLowercase(String s, int length) {
    if (s.length != length) return false;
    for (var i = 0; i < s.length; i++) {
      final c = s.codeUnitAt(i);
      final digit = c >= 0x30 && c <= 0x39;
      final letter = c >= 0x61 && c <= 0x66;
      if (!digit && !letter) return false;
    }
    return true;
  }

  /// True when [s] has exactly [length] characters, all hex (any case).
  static bool isHex(String s, int length) {
    if (s.length != length) return false;
    for (var i = 0; i < s.length; i++) {
      if (_nibble(s.codeUnitAt(i)) < 0) return false;
    }
    return true;
  }

  static int _nibble(int c) {
    if (c >= 0x30 && c <= 0x39) return c - 0x30;
    if (c >= 0x61 && c <= 0x66) return c - 0x61 + 10;
    if (c >= 0x41 && c <= 0x46) return c - 0x41 + 10;
    return -1;
  }
}

/// Unsigned big-endian bytes to [BigInt].
BigInt bytesToBigInt(List<int> bytes) {
  var result = BigInt.zero;
  for (final b in bytes) {
    result = (result << 8) | BigInt.from(b & 0xff);
  }
  return result;
}

/// [value] (0 <= value < 2^(8*length)) as unsigned big-endian bytes.
Uint8List bigIntToBytes(BigInt value, [int length = 32]) {
  if (value.isNegative || value.bitLength > length * 8) {
    throw ArgumentError('Value does not fit in $length bytes');
  }
  return Hex.decode(value.toRadixString(16).padLeft(length * 2, '0'));
}

/// Concatenates byte lists.
Uint8List concatBytes(List<List<int>> parts) {
  final out = BytesBuilder(copy: false);
  for (final p in parts) {
    out.add(p);
  }
  return out.toBytes();
}
