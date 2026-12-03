import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Safety number of a private chat ("Mã an toàn"), the same on both phones.
///
/// SHA-256 of the two lowercase public keys (hex), sorted and concatenated.
/// The 32 hash bytes are read as one big number; its last 60 decimal digits
/// are shown as 12 groups of 5 digits. Comparing them in person proves that
/// nobody swapped a key.
List<String> safetyNumberGroups(String myPublicKeyHex, String peerPublicKeyHex) {
  final keys = <String>[myPublicKeyHex.toLowerCase(), peerPublicKeyHex.toLowerCase()]..sort();
  final digest = sha256.convert(utf8.encode(keys.join())).bytes;
  var value = BigInt.zero;
  for (final byte in digest) {
    value = (value << 8) | BigInt.from(byte);
  }
  final digits = (value % BigInt.from(10).pow(60)).toString().padLeft(60, '0');
  return <String>[for (var i = 0; i < 60; i += 5) digits.substring(i, i + 5)];
}

/// The 12 groups as 3 lines of 4 groups, separated by two spaces.
String formatSafetyNumber(List<String> groups) {
  final lines = <String>[];
  for (var i = 0; i < groups.length; i += 4) {
    lines.add(groups.sublist(i, i + 4 > groups.length ? groups.length : i + 4).join('  '));
  }
  return lines.join('\n');
}
