import '../../nostr/nip19.dart';

/// Short form of an npub for headers: first 10 characters, "…", last 8.
String shortNpub(String npub) {
  if (npub.length <= 19) return npub;
  return '${npub.substring(0, 10)}…${npub.substring(npub.length - 8)}';
}

/// The npub of [publicKeyHex]; falls back to the hex key if it cannot be
/// encoded (never throws).
String npubOf(String publicKeyHex) {
  try {
    return Nip19.encodeNpub(publicKeyHex);
  } catch (_) {
    return publicKeyHex;
  }
}
