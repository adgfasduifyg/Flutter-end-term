import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../nostr/crypto/hex.dart';
import '../nostr/keys.dart';
import '../nostr/nip19.dart';
import '../l10n/l10n.dart';

/// Module 4: private groups and public channels. Event kinds, tags and the
/// codes people share. Pure Dart (no Flutter), like `lib/nostr`.
///
/// Private group: a random secret key per group. The public key G0 of the
/// first key is the group id, which never changes. A message is an unsigned
/// rumor (kind 14, tag `["h", G0]`) sealed by the member and gift-wrapped to
/// the group's current key G (NIP-59, the same code as NIP-17), so relays
/// only see a one-time key writing to G.
///
/// Group administration (26/11/2026): the owner (creator) alone adds and
/// removes members and approves people who join with the key. Each change
/// of members gives the group a new key (key epoch + 1), sent to every
/// member in a private invite: a removed member cannot read new messages
/// and a new member cannot read old ones. Members' apps drop messages from
/// anyone the owner has not admitted. The owner can also change the key at
/// any time.
///
/// Public channel: a key pair per channel. Posts are ordinary public kind-1
/// notes signed by the channel key, the name and description its kind-0
/// metadata. Only the phone holding the channel secret can post; anyone
/// with the channel npub can follow (read) it.
class RoomKinds {
  RoomKinds._();

  /// Group message (inside a wrap to the group key): same kind as NIP-17.
  static const int groupMessage = 14;

  /// Haha group invite, sent as a NIP-17 private message (wrapped to the new
  /// member, never to the group): content = [GroupInvite] JSON with the
  /// group secret. Not a public NIP.
  static const int groupInvite = 1820;

  /// Haha group event (inside a wrap to the group key): content =
  /// [GroupEvent] JSON (info, join, leave, add, request, decline, remove,
  /// rekey). Not a public NIP.
  static const int groupEvent = 1821;

  /// Channel metadata (NIP-01 kind 0, signed by the channel key).
  static const int channelMetadata = 0;

  /// Channel post (NIP-01 kind 1, signed by the channel key).
  static const int channelPost = 1;
}

/// Tag naming the group of a group message: `["h", <group public key>]`.
const String groupTag = 'h';

/// Longest group or channel name (characters).
const int maxRoomNameLength = 64;

/// Longest group or channel description (characters).
const int maxRoomAboutLength = 300;

/// Most members one group keeps (invites, member list).
const int maxGroupMembers = 200;

/// Longest member nickname carried in invites and group info.
const int maxMemberNameLength = 40;

/// Name or description as it is stored and sent: control characters and
/// bidi overrides removed, trimmed, cut to [maxRunes]. Null when empty.
String? cleanRoomText(String? raw, int maxRunes) {
  if (raw == null) return null;
  var text = raw
      .replaceAll(RegExp(r'[\u0000-\u0009\u000b-\u001f\u007f-\u009f]'), ' ')
      .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '')
      .trim();
  if (text.runes.length > maxRunes) {
    text = String.fromCharCodes(text.runes.take(maxRunes)).trim();
  }
  return text.isEmpty ? null : text;
}

/// The group key as people share it: `HAHA-XXXXX-XXXXX-…` (Crockford
/// base32 of the 32-byte secret and a 2-byte checksum, 11 groups of 5).
/// Letters are case-insensitive, O reads as 0, I and L as 1, spaces and
/// dashes are ignored, so a key typed by hand or copied with line breaks
/// still works; a typo fails the checksum instead of joining a wrong group.
class GroupKeyCode {
  GroupKeyCode._();

  static const String prefix = 'HAHA';
  static const String _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const int _secretLength = 32;
  static const int _checksumLength = 2;

  /// 34 bytes = 272 bits = 55 characters (the last one carries 2 bits).
  static const int _codeChars = 55;

  /// Code for [secretHex] (64 hex characters, a valid secret key).
  static String encode(String secretHex) {
    NostrKeyPair.fromPrivateKey(secretHex);
    final secret = Hex.decode(secretHex);
    final bytes = Uint8List(_secretLength + _checksumLength)
      ..setRange(0, _secretLength, secret)
      ..setRange(_secretLength, _secretLength + _checksumLength, _checksum(secret));
    final chars = _toBase32(bytes);
    final groups = <String>[for (var i = 0; i < chars.length; i += 5) chars.substring(i, i + 5)];
    return '$prefix-${groups.join('-')}';
  }

  /// The secret (64 lowercase hex) in [input], or null when it is not a
  /// valid group key. Also accepts a `haha://group/<code>` link. Never throws.
  static String? decode(String input) {
    try {
      var s = input.trim();
      final link = RoomLinks.parse(s);
      if (link != null) {
        if (link.type != RoomLinkType.group) return null;
        s = link.value;
      }
      s = s.toUpperCase().replaceAll(RegExp(r'[\s\-_.]'), '');
      if (s.startsWith(prefix)) s = s.substring(prefix.length);
      s = s.replaceAll('O', '0').replaceAll('I', '1').replaceAll('L', '1');
      if (s.length != _codeChars) return null;
      final bytes = _fromBase32(s);
      if (bytes == null || bytes.length != _secretLength + _checksumLength) return null;
      final secret = Uint8List.sublistView(bytes, 0, _secretLength);
      final check = _checksum(secret);
      if (bytes[_secretLength] != check[0] || bytes[_secretLength + 1] != check[1]) return null;
      final hex = Hex.encode(secret);
      NostrKeyPair.fromPrivateKey(hex);
      return hex;
    } catch (_) {
      return null;
    }
  }

  static List<int> _checksum(List<int> secret) =>
      sha256.convert(<int>[...utf8.encode('haha-group-key'), ...secret]).bytes.sublist(0, 2);

  static String _toBase32(List<int> bytes) {
    final out = StringBuffer();
    var buffer = 0;
    var bits = 0;
    for (final byte in bytes) {
      buffer = (buffer << 8) | byte;
      bits += 8;
      while (bits >= 5) {
        bits -= 5;
        out.write(_alphabet[(buffer >> bits) & 31]);
      }
      buffer &= (1 << bits) - 1;
    }
    if (bits > 0) out.write(_alphabet[(buffer << (5 - bits)) & 31]);
    return out.toString();
  }

  static Uint8List? _fromBase32(String chars) {
    final out = <int>[];
    var buffer = 0;
    var bits = 0;
    for (var i = 0; i < chars.length; i++) {
      final v = _alphabet.indexOf(chars[i]);
      if (v < 0) return null;
      buffer = (buffer << 5) | v;
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        out.add((buffer >> bits) & 0xff);
      }
      buffer &= (1 << bits) - 1;
    }
    // The padding bits of the last character must be zero.
    if (buffer != 0) return null;
    return Uint8List.fromList(out);
  }
}

/// Kind of a `haha://` link for a room.
enum RoomLinkType { group, channel }

/// `haha://group/<group key code>` and `haha://channel/<channel npub>`: what
/// the QR codes of screens 12 and 25 hold, so the in-app scanner (and the
/// phone camera, through the haha:// intent filter) can open the join or
/// follow screen directly.
class RoomLinks {
  RoomLinks._();

  static const String scheme = 'haha';

  static String group(String code) => '$scheme://group/$code';
  static String channel(String npub) => '$scheme://channel/$npub';

  /// The type and value of a room link, or null when [input] is not one.
  static ({RoomLinkType type, String value})? parse(String input) {
    final s = input.trim();
    final match = RegExp(r'^haha://(group|channel)/([^?#\s]+)', caseSensitive: false).firstMatch(s);
    if (match == null) return null;
    final type = match.group(1)!.toLowerCase() == 'group'
        ? RoomLinkType.group
        : RoomLinkType.channel;
    final String value;
    try {
      value = Uri.decodeComponent(match.group(2)!);
    } on ArgumentError {
      // A broken %-escape (from a QR code anyone can make): not a room link.
      return null;
    } on FormatException {
      return null;
    }
    return (type: type, value: value);
  }
}

/// Channel code: the channel public key as `npub1…` (what screens 25 and 27
/// show). [parse] also takes nprofile, `nostr:` links, hex and
/// `haha://channel/<npub>`; it returns the lowercase hex key or null.
class ChannelCode {
  ChannelCode._();

  static String encode(String channelPubkey) => Nip19.encodeNpub(channelPubkey);

  static String? parse(String input) {
    var s = input.trim();
    final link = RoomLinks.parse(s);
    if (link != null) {
      if (link.type != RoomLinkType.channel) return null;
      s = link.value;
    }
    return Nip19.parsePublicKey(s);
  }
}

/// What a group invite (kind [RoomKinds.groupInvite]) carries. The owner
/// also sends one to every member when the group key changes (a higher
/// [epoch]): then [members] is the whole member list.
class GroupInvite {
  const GroupInvite({
    required this.secretHex,
    required this.name,
    this.about,
    this.ownerPubkey,
    this.members = const <String>[],
    this.roomId,
    this.epoch = 0,
    this.names = const <String, String>{},
  });

  final String secretHex;
  final String name;
  final String? about;
  final String? ownerPubkey;
  final List<String> members;

  /// The group id (public key of its first key). Null in invites made
  /// before 26/11/2026: the id is then the public key of [secretHex].
  final String? roomId;

  /// Key epoch: 0 for the first key, +1 at every key change.
  final int epoch;

  /// Nicknames of the members the owner knows, so a new member sees names
  /// instead of "anonNNNN".
  final Map<String, String> names;

  /// The group id of this invite.
  String get groupId => roomId ?? NostrKeyPair.fromPrivateKey(secretHex).publicKeyHex;

  String toJson() => jsonEncode(<String, Object?>{
    'v': 1,
    'key': secretHex,
    'name': name,
    if (about != null) 'about': about,
    if (ownerPubkey != null) 'owner': ownerPubkey,
    'members': members,
    if (roomId != null) 'id': roomId,
    if (epoch > 0) 'epoch': epoch,
    if (names.isNotEmpty) 'names': names,
  });

  /// Null when [content] is not a valid invite.
  static GroupInvite? parse(String content) {
    try {
      final json = jsonDecode(content);
      if (json is! Map<String, dynamic>) return null;
      final key = json['key'];
      if (key is! String || !Hex.isLowercase(key, 64)) return null;
      NostrKeyPair.fromPrivateKey(key);
      final owner = json['owner'];
      final id = json['id'];
      final epoch = json['epoch'];
      return GroupInvite(
        secretHex: key,
        name: cleanRoomText(json['name'] as String?, maxRoomNameLength) ?? l10n.group,
        about: cleanRoomText(json['about'] as String?, maxRoomAboutLength),
        ownerPubkey: owner is String && isValidPublicKeyHex(owner) ? owner : null,
        members: _keys(json['members']),
        roomId: id is String && isValidPublicKeyHex(id) ? id : null,
        epoch: epoch is int && epoch > 0 ? epoch : 0,
        names: _names(json['names']),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Type of a group event (sent by name in the JSON).
enum GroupEventType { info, join, leave, add, request, decline, remove, rekey, dissolve }

/// A group event (kind [RoomKinds.groupEvent]) inside a wrap to the group.
/// `info`: name, description and members (sent by the owner when the group
/// is created, at every key change and about every 2 days); `join`: the
/// sender joined with the key (before 26/11/2026; read as a request now);
/// `leave`: the sender left; `add`: the owner added [members]; `request`:
/// the sender has the key and asks the owner to be admitted; `decline`:
/// the owner refused the request of [members]; `remove`: the owner removed
/// [members]; `rekey`: the owner changed the group key; `dissolve`
/// (28/11/2026): the owner deleted the group for everyone. Only the owner's
/// info, add, decline, remove, rekey and dissolve count.
class GroupEvent {
  const GroupEvent({
    required this.type,
    this.name,
    this.about,
    this.members = const <String>[],
    this.names = const <String, String>{},
  });

  final GroupEventType type;
  final String? name;
  final String? about;
  final List<String> members;

  /// `info`: nicknames of the members the owner knows.
  final Map<String, String> names;

  String toJson() => jsonEncode(<String, Object?>{
    'v': 1,
    't': type.name,
    if (name != null) 'name': name,
    if (about != null) 'about': about,
    if (members.isNotEmpty) 'members': members,
    if (names.isNotEmpty) 'names': names,
  });

  static GroupEvent? parse(String content) {
    try {
      final json = jsonDecode(content);
      if (json is! Map<String, dynamic>) return null;
      final t = json['t'];
      final type = GroupEventType.values.where((v) => v.name == t).firstOrNull;
      if (type == null) return null;
      return GroupEvent(
        type: type,
        name: cleanRoomText(json['name'] as String?, maxRoomNameLength),
        about: cleanRoomText(json['about'] as String?, maxRoomAboutLength),
        members: _keys(json['members']),
        names: _names(json['names']),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Name and description in a channel's kind-0 metadata.
class ChannelMetadata {
  const ChannelMetadata({required this.name, this.about});

  final String? name;
  final String? about;

  String toJson() => jsonEncode(<String, Object?>{
    if (name != null) 'name': name,
    if (about != null) 'about': about,
  });

  static ChannelMetadata? parse(String content) {
    try {
      final json = jsonDecode(content);
      if (json is! Map<String, dynamic>) return null;
      final name = json['name'] ?? json['display_name'];
      return ChannelMetadata(
        name: cleanRoomText(name is String ? name : null, maxRoomNameLength),
        about: cleanRoomText(
          json['about'] is String ? json['about'] as String : null,
          maxRoomAboutLength,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Member nicknames in a JSON object (valid keys, cleaned names), at most
/// [maxGroupMembers].
Map<String, String> _names(Object? raw) {
  if (raw is! Map) return const <String, String>{};
  final out = <String, String>{};
  for (final entry in raw.entries) {
    final key = entry.key;
    final value = entry.value;
    if (key is! String || value is! String) continue;
    final pubkey = key.trim().toLowerCase();
    if (!isValidPublicKeyHex(pubkey)) continue;
    final name = cleanRoomText(value, maxMemberNameLength);
    if (name == null) continue;
    out[pubkey] = name;
    if (out.length == maxGroupMembers) break;
  }
  return out;
}

/// Valid public keys in a JSON list (others dropped), each once, at most
/// [maxGroupMembers].
List<String> _keys(Object? raw) {
  if (raw is! List) return const <String>[];
  final out = <String>[];
  for (final item in raw) {
    if (item is! String) continue;
    final key = item.trim().toLowerCase();
    if (out.contains(key) || !isValidPublicKeyHex(key)) continue;
    out.add(key);
    if (out.length == maxGroupMembers) break;
  }
  return out;
}
