import 'dart:convert';

import 'package:isar_community/isar.dart';

import '../models/app_settings.dart';
import '../models/blocked_user.dart';
import '../models/contact.dart';
import '../models/processed_event.dart';
import '../models/room.dart';
import '../models/room_message.dart';
import '../models/stored_message.dart';
import 'at_rest_cipher.dart';

/// 28/11/2026 (user request): an encryption layer over the whole local
/// database, so that a copy of the Isar file alone (a backup, a forensic
/// image, a leaked file) shows no public key, message id, group id, name,
/// nickname, relay address or PIN hash. Texts, files, secrets and ratchet
/// state were already encrypted; this covers the rest.
///
/// * Lookup columns (contact and blocked keys, message ids, the peer of a
///   message, room ids, the room of a message, processed event ids) hold a
///   blind index: HMAC-SHA256 of the value under a key derived from the
///   at-rest key ([AtRestCipher.blindIndex]). Rows are still found by exact
///   value with the same Isar indexes; the column tells nothing without the
///   key, not even that two phones know the same person.
/// * The values themselves and the other identifying fields are kept in one
///   AES-256-GCM JSON blob per row (`sealedCipher`), decrypted when a row is
///   read ([AtRestCipher.openJson] caches it, so a watch that reloads a long
///   chat does not decrypt every row again).
/// * Left in clear: times, counters, statuses, flags (favourite, blocked,
///   verified), kinds and the sizes of the encrypted fields. They show how
///   much and when the phone is used, not with whom or what.
///
/// Every repository reads rows through the `open*` helpers and writes them
/// through the `seal*` ones below. [sealLegacyRows] converts a database
/// written before this layer, once, at start-up.
const String _pubkeyPurpose = 'pubkey';
const String _messagePurpose = 'message';
const String _roomPurpose = 'room';
const String _eventPurpose = 'event';

extension SealedLookups on AtRestCipher {
  /// Blind index of a public key (contacts, blocklist, the peer of a
  /// message).
  String pubkeyIndex(String pubkey) => blindIndex(_pubkeyPurpose, pubkey);

  /// Blind index of a message id (private and room messages).
  String messageIndex(String messageId) => blindIndex(_messagePurpose, messageId);

  /// Blind index of a group or channel id.
  String roomIndex(String roomId) => blindIndex(_roomPurpose, roomId);

  /// Blind index of a relay event id (processed gift wraps).
  String eventIndex(String eventId) => blindIndex(_eventPurpose, eventId);
}

/// The sealed blob for [fields]: [current] itself when it already holds
/// exactly them (no new ciphertext, so watchers that cache by ciphertext do
/// not decrypt the row again), else a new encryption.
List<int> _seal(AtRestCipher c, List<int>? current, Map<String, Object?> fields) {
  final json = jsonEncode(fields);
  final existing = c.openJson(current);
  if (current != null && existing != null && jsonEncode(existing) == json) return current;
  return c.encryptText(json);
}

/// Opens [rows] with [open] (dropping the ones that cannot be read), giving
/// frames a chance to be drawn every few milliseconds; stops early once
/// [cancelled] returns true. Each first open of a row costs one decryption.
Future<List<R>> openSliced<R>(
  List<R> rows,
  bool Function(R row) open,
  bool Function() cancelled,
) async {
  final out = <R>[];
  final slice = Stopwatch()..start();
  for (final r in rows) {
    if (open(r)) out.add(r);
    if (slice.elapsed > const Duration(milliseconds: 6)) {
      await Future<void>.delayed(Duration.zero);
      if (cancelled()) return out;
      slice.reset();
    }
  }
  return out;
}

String? _str(Map<String, dynamic>? j, String key) {
  final v = j?[key];
  return v is String ? v : null;
}

List<String> _strs(Map<String, dynamic>? j, String key) {
  final v = j?[key];
  return v is List ? v.whereType<String>().toList() : <String>[];
}

// --- Contact ---------------------------------------------------------------

extension SealedContact on Contact {
  /// Fills the lookup column and the sealed blob from the plain fields.
  Contact sealWith(AtRestCipher c) {
    pubkeyIndex = c.pubkeyIndex(pubkey);
    sealedCipher = _seal(c, sealedCipher, <String, Object?>{
      'p': pubkey,
      if (localName != null) 'n': localName,
      if (peerNickname != null) 'k': peerNickname,
      if (lastMessageId != null) 'm': lastMessageId,
      if (inboxRelays.isNotEmpty) 'r': inboxRelays,
    });
    legacyLocalName = null;
    legacyPeerNickname = null;
    legacyLastMessageId = null;
    legacyInboxRelays = <String>[];
    return this;
  }

  /// Fills the plain fields from the sealed blob. [knownPubkey] is used when
  /// the blob cannot be read (the row was found by it). False when the row
  /// cannot be read at all.
  bool openWith(AtRestCipher c, {String? knownPubkey}) {
    final j = c.openJson(sealedCipher);
    final key = _str(j, 'p') ?? knownPubkey;
    if (key == null) {
      pubkey = '';
      return false;
    }
    pubkey = key;
    localName = _str(j, 'n');
    peerNickname = _str(j, 'k');
    lastMessageId = _str(j, 'm');
    inboxRelays = _strs(j, 'r');
    return j != null;
  }
}

extension SealedContacts on IsarCollection<Contact> {
  Future<Contact?> byPubkey(AtRestCipher c, String pubkey) async {
    final row = await getByPubkeyIndex(c.pubkeyIndex(pubkey));
    return row?..openWith(c, knownPubkey: pubkey);
  }

  Future<List<Contact?>> allByPubkey(AtRestCipher c, List<String> pubkeys) async {
    final rows = await getAllByPubkeyIndex(<String>[for (final k in pubkeys) c.pubkeyIndex(k)]);
    return <Contact?>[
      for (var i = 0; i < rows.length; i++) rows[i]?..openWith(c, knownPubkey: pubkeys[i]),
    ];
  }

  Future<int> putSealed(AtRestCipher c, Contact row) => put(row.sealWith(c));

  Future<bool> deleteByPubkeyOf(AtRestCipher c, String pubkey) =>
      deleteByPubkeyIndex(c.pubkeyIndex(pubkey));
}

// --- BlockedUser -----------------------------------------------------------

extension SealedBlockedUser on BlockedUser {
  BlockedUser sealWith(AtRestCipher c) {
    pubkeyIndex = c.pubkeyIndex(pubkey);
    sealedCipher = _seal(c, sealedCipher, <String, Object?>{
      'p': pubkey,
      if (name != null) 'n': name,
    });
    legacyName = null;
    return this;
  }

  bool openWith(AtRestCipher c, {String? knownPubkey}) {
    final j = c.openJson(sealedCipher);
    final key = _str(j, 'p') ?? knownPubkey;
    pubkey = key ?? '';
    name = _str(j, 'n');
    return j != null && key != null;
  }
}

extension SealedBlockedUsers on IsarCollection<BlockedUser> {
  Future<BlockedUser?> byPubkey(AtRestCipher c, String pubkey) async {
    final row = await getByPubkeyIndex(c.pubkeyIndex(pubkey));
    return row?..openWith(c, knownPubkey: pubkey);
  }

  Future<bool> hasPubkey(AtRestCipher c, String pubkey) async =>
      await getByPubkeyIndex(c.pubkeyIndex(pubkey)) != null;

  Future<int> putSealed(AtRestCipher c, BlockedUser row) => put(row.sealWith(c));

  Future<bool> deleteByPubkeyOf(AtRestCipher c, String pubkey) =>
      deleteByPubkeyIndex(c.pubkeyIndex(pubkey));
}

// --- StoredMessage ---------------------------------------------------------

extension SealedStoredMessage on StoredMessage {
  StoredMessage sealWith(AtRestCipher c) {
    messageIndex = c.messageIndex(messageId);
    peerIndex = c.pubkeyIndex(peerPubkey);
    sealedCipher = _seal(c, sealedCipher, <String, Object?>{
      'i': messageId,
      'p': peerPubkey,
      if (replyTo != null) 'r': replyTo,
    });
    legacyReplyTo = null;
    return this;
  }

  bool openWith(AtRestCipher c, {String? knownId, String? knownPeer}) {
    final j = c.openJson(sealedCipher);
    messageId = _str(j, 'i') ?? knownId ?? '';
    peerPubkey = _str(j, 'p') ?? knownPeer ?? '';
    replyTo = _str(j, 'r');
    return j != null;
  }
}

extension SealedStoredMessages on IsarCollection<StoredMessage> {
  Future<StoredMessage?> byMessageId(AtRestCipher c, String messageId) async {
    final row = await getByMessageIndex(c.messageIndex(messageId));
    return row?..openWith(c, knownId: messageId);
  }

  Future<bool> hasMessageId(AtRestCipher c, String messageId) async =>
      await getByMessageIndex(c.messageIndex(messageId)) != null;

  Future<int> putSealed(AtRestCipher c, StoredMessage row) => put(row.sealWith(c));
}

// --- Room ------------------------------------------------------------------

Map<String, Object?> _memberJson(RoomMemberEntry m) => <String, Object?>{
  'p': m.pubkey,
  'a': m.active,
  't': m.changedAt,
  if (m.nickname != null) 'n': m.nickname,
};

RoomMemberEntry? _memberFrom(Object? raw) {
  if (raw is! Map) return null;
  final p = raw['p'];
  if (p is! String) return null;
  final t = raw['t'];
  final n = raw['n'];
  return RoomMemberEntry()
    ..pubkey = p
    ..active = raw['a'] != false
    ..changedAt = t is int ? t : 0
    ..nickname = n is String ? n : null;
}

Map<String, Object?> _requestJson(JoinRequestEntry q) => <String, Object?>{
  'p': q.pubkey,
  't': q.at,
  if (q.nickname != null) 'n': q.nickname,
  if (q.viaKey != null) 'v': q.viaKey,
};

JoinRequestEntry? _requestFrom(Object? raw) {
  if (raw is! Map) return null;
  final p = raw['p'];
  if (p is! String) return null;
  final t = raw['t'];
  final n = raw['n'];
  final v = raw['v'];
  return JoinRequestEntry()
    ..pubkey = p
    ..at = t is int ? t : 0
    ..nickname = n is String ? n : null
    ..viaKey = v is String ? v : null;
}

extension SealedRoom on Room {
  Room sealWith(AtRestCipher c) {
    roomIndex = c.roomIndex(roomId);
    sealedCipher = _seal(c, sealedCipher, <String, Object?>{
      'i': roomId,
      'n': name,
      if (about != null) 'a': about,
      if (ownerPubkey != null) 'o': ownerPubkey,
      if (members.isNotEmpty) 'm': <Object>[for (final m in members) _memberJson(m)],
      if (joinRequests.isNotEmpty) 'q': <Object>[for (final q in joinRequests) _requestJson(q)],
      if (lastSenderPubkey != null) 's': lastSenderPubkey,
      if (lastMessageId != null) 'l': lastMessageId,
    });
    legacyName = null;
    legacyAbout = null;
    legacyOwnerPubkey = null;
    legacyMembers = <RoomMemberEntry>[];
    legacyLastSenderPubkey = null;
    legacyLastMessageId = null;
    legacyJoinRequests = <JoinRequestEntry>[];
    return this;
  }

  bool openWith(AtRestCipher c, {String? knownId}) {
    final j = c.openJson(sealedCipher);
    roomId = _str(j, 'i') ?? knownId ?? '';
    name = _str(j, 'n') ?? '';
    about = _str(j, 'a');
    ownerPubkey = _str(j, 'o');
    final m = j?['m'];
    members = <RoomMemberEntry>[
      if (m is List)
        for (final e in m) ?_memberFrom(e),
    ];
    final q = j?['q'];
    joinRequests = <JoinRequestEntry>[
      if (q is List)
        for (final e in q) ?_requestFrom(e),
    ];
    lastSenderPubkey = _str(j, 's');
    lastMessageId = _str(j, 'l');
    return j != null && roomId.isNotEmpty;
  }
}

extension SealedRooms on IsarCollection<Room> {
  Future<Room?> byRoomId(AtRestCipher c, String roomId) async {
    final row = await getByRoomIndex(c.roomIndex(roomId));
    return row?..openWith(c, knownId: roomId);
  }

  Room? byRoomIdSync(AtRestCipher c, String roomId) {
    final row = getByRoomIndexSync(c.roomIndex(roomId));
    return row?..openWith(c, knownId: roomId);
  }

  Future<bool> hasRoomId(AtRestCipher c, String roomId) async =>
      await getByRoomIndex(c.roomIndex(roomId)) != null;

  /// Every room that can be read, opened.
  Future<List<Room>> allOpened(AtRestCipher c) async => <Room>[
    for (final r in await where().findAll())
      if (r.openWith(c)) r,
  ];

  Future<int> putSealed(AtRestCipher c, Room row) => put(row.sealWith(c));

  Future<bool> deleteByRoomIdOf(AtRestCipher c, String roomId) =>
      deleteByRoomIndex(c.roomIndex(roomId));
}

// --- RoomMessageRow --------------------------------------------------------

extension SealedRoomMessage on RoomMessageRow {
  RoomMessageRow sealWith(AtRestCipher c) {
    messageIndex = c.messageIndex(messageId);
    roomIndex = c.roomIndex(roomId);
    sealedCipher = _seal(c, sealedCipher, <String, Object?>{
      'i': messageId,
      'r': roomId,
      's': senderPubkey,
      if (directPeer != null) 'd': directPeer,
      if (wrapToKey != null) 'w': wrapToKey,
      if (replyTo != null) 'y': replyTo,
    });
    legacySenderPubkey = null;
    legacyDirectPeer = null;
    legacyWrapToKey = null;
    legacyReplyTo = null;
    return this;
  }

  bool openWith(AtRestCipher c, {String? knownId, String? knownRoom}) {
    final j = c.openJson(sealedCipher);
    messageId = _str(j, 'i') ?? knownId ?? '';
    roomId = _str(j, 'r') ?? knownRoom ?? '';
    senderPubkey = _str(j, 's') ?? '';
    directPeer = _str(j, 'd');
    wrapToKey = _str(j, 'w');
    replyTo = _str(j, 'y');
    return j != null;
  }
}

extension SealedRoomMessages on IsarCollection<RoomMessageRow> {
  Future<RoomMessageRow?> byMessageId(AtRestCipher c, String messageId) async {
    final row = await getByMessageIndex(c.messageIndex(messageId));
    return row?..openWith(c, knownId: messageId);
  }

  Future<bool> hasMessageId(AtRestCipher c, String messageId) async =>
      await getByMessageIndex(c.messageIndex(messageId)) != null;

  Future<int> putSealed(AtRestCipher c, RoomMessageRow row) => put(row.sealWith(c));
}

// --- ProcessedEvent --------------------------------------------------------

extension SealedProcessedEvents on IsarCollection<ProcessedEvent> {
  Future<bool> hasEvent(AtRestCipher c, String eventId) async =>
      await getByEventId(c.eventIndex(eventId)) != null;

  /// Inside a write transaction.
  Future<void> addEvent(AtRestCipher c, String eventId, DateTime at) async {
    final index = c.eventIndex(eventId);
    if (await getByEventId(index) != null) return;
    await put(
      ProcessedEvent()
        ..eventId = index
        ..format = 1
        ..processedAt = at,
    );
  }
}

// --- AppSettings -----------------------------------------------------------

/// The private settings fields (nickname, relay list, PIN hash), sealed in
/// `AppSettings.privateCipher`.
class PrivateSettings {
  PrivateSettings({this.nickname, this.relayDirectory, this.appLockPinHash});

  String? nickname;
  String? relayDirectory;
  String? appLockPinHash;

  static PrivateSettings of(AppSettings s, AtRestCipher c) {
    final j = c.openJson(s.privateCipher);
    if (j == null) {
      // Before 28/11/2026 (or never written): the clear columns.
      return PrivateSettings(
        nickname: s.legacyNickname,
        relayDirectory: s.legacyRelayDirectory,
        appLockPinHash: s.legacyAppLockPinHash,
      );
    }
    return PrivateSettings(
      nickname: _str(j, 'n'),
      relayDirectory: _str(j, 'r'),
      appLockPinHash: _str(j, 'p'),
    );
  }

  void writeTo(AppSettings s, AtRestCipher c) {
    s
      ..privateCipher = c.encryptText(
        jsonEncode(<String, Object?>{
          if (nickname != null) 'n': nickname,
          if (relayDirectory != null) 'r': relayDirectory,
          if (appLockPinHash != null) 'p': appLockPinHash,
        }),
      )
      ..legacyNickname = null
      ..legacyRelayDirectory = null
      ..legacyAppLockPinHash = null;
  }
}

// --- migration -------------------------------------------------------------

/// Converts rows written before 28/11/2026 (clear keys, ids and names) to
/// the sealed format, in one write transaction. Rows already sealed are
/// left alone, so it is safe to run at every start; on a database that is
/// already converted it costs a few filtered reads. Returns the number of
/// rows converted.
Future<int> sealLegacyRows(Isar isar, AtRestCipher c) async {
  final contacts = await isar.contacts.filter().sealedCipherIsNull().findAll();
  final blocked = await isar.blockedUsers.filter().sealedCipherIsNull().findAll();
  final messages = await isar.storedMessages.filter().sealedCipherIsNull().findAll();
  final rooms = await isar.rooms.filter().sealedCipherIsNull().findAll();
  final roomMessages = await isar.roomMessageRows.filter().sealedCipherIsNull().findAll();
  final events = await isar.processedEvents.filter().not().formatEqualTo(1).findAll();
  final settings = await isar.appSettings.get(0);
  final settingsLegacy =
      settings != null &&
      settings.privateCipher == null &&
      (settings.legacyNickname != null ||
          settings.legacyRelayDirectory != null ||
          settings.legacyAppLockPinHash != null);
  final total =
      contacts.length +
      blocked.length +
      messages.length +
      rooms.length +
      roomMessages.length +
      events.length +
      (settingsLegacy ? 1 : 0);
  if (total == 0) return 0;
  await isar.writeTxn(() async {
    for (final r in contacts) {
      r
        ..pubkey = r.pubkeyIndex
        ..localName = r.legacyLocalName
        ..peerNickname = r.legacyPeerNickname
        ..lastMessageId = r.legacyLastMessageId
        ..inboxRelays = List<String>.of(r.legacyInboxRelays)
        ..sealWith(c);
    }
    await isar.contacts.putAll(contacts);
    for (final r in blocked) {
      r
        ..pubkey = r.pubkeyIndex
        ..name = r.legacyName
        ..sealWith(c);
    }
    await isar.blockedUsers.putAll(blocked);
    for (final r in messages) {
      r
        ..messageId = r.messageIndex
        ..peerPubkey = r.peerIndex
        ..replyTo = r.legacyReplyTo
        ..sealWith(c);
    }
    await isar.storedMessages.putAll(messages);
    for (final r in rooms) {
      r
        ..roomId = r.roomIndex
        ..name = r.legacyName ?? ''
        ..about = r.legacyAbout
        ..ownerPubkey = r.legacyOwnerPubkey
        ..members = List<RoomMemberEntry>.of(r.legacyMembers)
        ..joinRequests = List<JoinRequestEntry>.of(r.legacyJoinRequests)
        ..lastSenderPubkey = r.legacyLastSenderPubkey
        ..lastMessageId = r.legacyLastMessageId
        ..sealWith(c);
    }
    await isar.rooms.putAll(rooms);
    for (final r in roomMessages) {
      r
        ..messageId = r.messageIndex
        ..roomId = r.roomIndex
        ..senderPubkey = r.legacySenderPubkey ?? ''
        ..directPeer = r.legacyDirectPeer
        ..wrapToKey = r.legacyWrapToKey
        ..replyTo = r.legacyReplyTo
        ..sealWith(c);
    }
    await isar.roomMessageRows.putAll(roomMessages);
    for (final e in events) {
      e
        ..eventId = c.eventIndex(e.eventId)
        ..format = 1;
    }
    await isar.processedEvents.putAll(events);
    if (settingsLegacy) {
      PrivateSettings.of(settings, c).writeTo(settings, c);
      await isar.appSettings.put(settings);
    }
  });
  return total;
}

// --- opening query results -------------------------------------------------

extension OpenContacts on List<Contact> {
  /// The rows that can be read, opened (in order).
  List<Contact> openedWith(AtRestCipher c) => <Contact>[
    for (final r in this)
      if (r.openWith(c)) r,
  ];
}

extension OpenBlockedUsers on List<BlockedUser> {
  List<BlockedUser> openedWith(AtRestCipher c) => <BlockedUser>[
    for (final r in this)
      if (r.openWith(c)) r,
  ];
}

extension OpenStoredMessages on List<StoredMessage> {
  List<StoredMessage> openedWith(AtRestCipher c) => <StoredMessage>[
    for (final r in this)
      if (r.openWith(c)) r,
  ];
}

extension OpenRoomMessages on List<RoomMessageRow> {
  List<RoomMessageRow> openedWith(AtRestCipher c) => <RoomMessageRow>[
    for (final r in this)
      if (r.openWith(c)) r,
  ];
}
