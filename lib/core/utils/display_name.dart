/// Default anonymous name for a public key, e.g. "anon1630".
///
/// Derived from the first 8 hex chars so it is stable for a given key and
/// identical on every phone.
String anonNameFor(String publicKeyHex) {
  final head = publicKeyHex.length >= 8 ? publicKeyHex.substring(0, 8) : publicKeyHex;
  final value = int.tryParse(head, radix: 16) ?? 0;
  return 'anon${(value % 10000).toString().padLeft(4, '0')}';
}

/// Picks the name to show for a contact: local name, then the nickname the
/// peer sent, then the anonymous name.
String displayNameFor({
  required String publicKeyHex,
  String? localName,
  String? peerNickname,
}) {
  final local = localName?.trim();
  if (local != null && local.isNotEmpty) return local;
  final nick = peerNickname?.trim();
  if (nick != null && nick.isNotEmpty) return nick;
  return anonNameFor(publicKeyHex);
}

/// First visible letter for an avatar ("C" for "Claire Martin").
String avatarInitial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  final first = String.fromCharCode(trimmed.runes.first);
  return first.toUpperCase();
}
