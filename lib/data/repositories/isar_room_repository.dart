import 'dart:async';
import 'dart:convert';

import 'package:isar_community/isar.dart';

import '../../core/utils/display_name.dart';
import '../../domain/chat_models.dart';
import '../../domain/message_status.dart';
import '../../domain/room_models.dart';
import '../../nostr/nip19.dart';
import '../../rooms/room_protocol.dart';
import '../../rooms/room_store.dart';
import '../../rooms/room_texts.dart';
import '../local/at_rest_cipher.dart';
import '../local/isar_database.dart';
import '../local/sealed_rows.dart';
import '../models/contact.dart';
import '../models/processed_event.dart';
import '../models/room.dart';
import '../models/room_message.dart';
import 'isar_message_store.dart' show chatPreviewOf;
import 'watch_support.dart';
import '../../l10n/l10n.dart';

/// Module 4: groups and channels in Isar. It is the [RoomStore] of the room
/// engine (texts, payloads and secrets encrypted with [AtRestCipher]) and
/// gives the screens decrypted views that follow every change.
class IsarRoomRepository implements RoomStore {
  IsarRoomRepository(this._isar, this._cipher, {required this._me, DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final Isar _isar;
  final AtRestCipher _cipher;

  /// Our public key (read lazily: there is no identity before onboarding).
  final String Function() _me;
  final DateTime Function() _now;

  // ---------------------------------------------------------------------------
  // RoomStore (engine side)
  // ---------------------------------------------------------------------------

  @override
  Future<List<RoomRecord>> rooms() async {
    final rows = await _isar.rooms.allOpened(_cipher);
    return <RoomRecord>[for (final r in rows) _toRecord(r)];
  }

  @override
  Future<RoomRecord?> room(String roomId) async {
    final row = await _isar.rooms.byRoomId(_cipher, roomId);
    return row == null ? null : _toRecord(row);
  }

  @override
  Future<bool> createRoom(
    RoomRecord room, {
    RoomIncomingRecord? firstLine,
    bool countAsUnread = false,
  }) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      if (await _isar.rooms.hasRoomId(_cipher, room.roomId)) return false;
      final secret = room.secretHex;
      final row = Room()
        ..roomId = room.roomId
        ..kind = room.kind
        ..name = room.name
        ..about = room.about
        ..secretCipher = secret == null ? null : _cipher.encryptText(secret)
        ..ownerPubkey = room.ownerPubkey
        ..joinedAt = room.joinedAt
        ..lastSyncAt = room.lastSyncAt
        ..infoAt = room.infoAt
        ..keyEpoch = room.keyEpoch
        ..keySetAt = room.keySetAt
        ..oldKeysCipher = _encryptOldKeys(room.oldKeys)
        ..joinState = room.joinState
        ..joinRequests = _requestEntries(room.joinRequests)
        ..members = <RoomMemberEntry>[
          for (final m in room.members)
            RoomMemberEntry()
              ..pubkey = m.pubkey
              ..active = m.active
              ..changedAt = m.changedAt
              ..nickname = m.nickname,
        ];
      if (firstLine != null) {
        await _putIncoming(row, firstLine, countAsUnread: countAsUnread);
      }
      await _isar.rooms.putSealed(_cipher, row);
      return true;
    });
  }

  @override
  Future<void> deleteRoom(String roomId) {
    return _write(() async {
      await _isar.roomMessageRows
          .where()
          .roomIndexEqualToAnyCreatedAt(_cipher.roomIndex(roomId))
          .deleteAll();
      await _isar.rooms.deleteByRoomIdOf(_cipher, roomId);
    });
  }

  @override
  Future<void> updateRoomInfo(String roomId, {String? name, String? about, required int infoAt}) {
    return _updateRoom(roomId, (r) {
      if (infoAt <= r.infoAt) return false;
      r.infoAt = infoAt;
      if (name != null) r.name = name;
      if (about != null) r.about = about;
      return true;
    });
  }

  @override
  Future<bool> updateMember(
    String roomId,
    String pubkey, {
    required bool active,
    required int changedAt,
    String? nickname,
  }) async {
    var changed = false;
    await _updateRoom(roomId, (r) {
      final members = List<RoomMemberEntry>.of(r.members);
      final index = members.indexWhere((m) => m.pubkey == pubkey);
      if (index < 0) {
        if (members.length >= maxGroupMembers * 2) return false;
        members.add(
          RoomMemberEntry()
            ..pubkey = pubkey
            ..active = active
            ..changedAt = changedAt
            ..nickname = nickname,
        );
        changed = active;
      } else {
        final m = members[index];
        var touched = false;
        if (nickname != null && nickname != m.nickname && changedAt >= m.changedAt) {
          m.nickname = nickname;
          touched = true;
        }
        if (changedAt >= m.changedAt && (m.active != active || changedAt > m.changedAt)) {
          changed = m.active != active;
          m.active = active;
          m.changedAt = changedAt;
          touched = true;
        }
        if (!touched) return false;
      }
      r.members = members;
      return true;
    });
    return changed;
  }

  @override
  Future<void> updateGroup(
    String roomId, {
    String? secretHex,
    int? keyEpoch,
    List<OldGroupKey>? oldKeys,
    RoomJoinState? joinState,
    DateTime? joinedAt,
    String? ownerPubkey,
    List<JoinRequestRecord>? joinRequests,
    int? keySetAt,
  }) {
    return _updateRoom(roomId, (r) {
      if (keySetAt != null) r.keySetAt = keySetAt;
      if (secretHex != null) r.secretCipher = _cipher.encryptText(secretHex);
      if (keyEpoch != null) r.keyEpoch = keyEpoch;
      if (oldKeys != null) r.oldKeysCipher = _encryptOldKeys(oldKeys);
      if (joinState != null) r.joinState = joinState;
      if (joinedAt != null) r.joinedAt = joinedAt;
      if (ownerPubkey != null) r.ownerPubkey = ownerPubkey;
      if (joinRequests != null) r.joinRequests = _requestEntries(joinRequests);
      return true;
    });
  }

  @override
  Future<void> addSentWrap(String roomId, String wrapId, String oneTimeSecretHex, int until) {
    return _updateRoom(roomId, (r) {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final list = <List<dynamic>>[
        for (final e in _decryptSentWraps(r.sentWrapsCipher))
          if ((e[2] as int) > now) e,
        <dynamic>[wrapId, oneTimeSecretHex, until],
      ];
      r.sentWrapsCipher = _cipher.encryptText(jsonEncode(list));
      return true;
    });
  }

  @override
  Future<List<(String, String)>> sentWraps(String roomId, int now) async {
    final r = await _isar.rooms.byRoomId(_cipher, roomId);
    if (r == null) return const <(String, String)>[];
    return <(String, String)>[
      for (final e in _decryptSentWraps(r.sentWrapsCipher))
        if ((e[2] as int) > now) (e[0] as String, e[1] as String),
    ];
  }

  @override
  Future<void> removeSentWraps(String roomId, Set<String> wrapIds) {
    return _updateRoom(roomId, (r) {
      final list = <List<dynamic>>[
        for (final e in _decryptSentWraps(r.sentWrapsCipher))
          if (!wrapIds.contains(e[0])) e,
      ];
      r.sentWrapsCipher = list.isEmpty ? null : _cipher.encryptText(jsonEncode(list));
      return true;
    });
  }

  List<List<dynamic>> _decryptSentWraps(List<int>? data) {
    if (data == null) return <List<dynamic>>[];
    try {
      return <List<dynamic>>[
        for (final e in jsonDecode(_cipher.decryptText(data)) as List<dynamic>) e as List<dynamic>,
      ];
    } catch (_) {
      return <List<dynamic>>[];
    }
  }

  List<int>? _encryptOldKeys(List<OldGroupKey> keys) => keys.isEmpty
      ? null
      : _cipher.encryptText(jsonEncode(<Object>[for (final k in keys) k.toJson()]));

  List<OldGroupKey> _decryptOldKeys(List<int>? data) {
    final json = _decryptOrNull(data);
    if (json == null) return const <OldGroupKey>[];
    try {
      final list = jsonDecode(json);
      if (list is! List) return const <OldGroupKey>[];
      return <OldGroupKey>[for (final item in list) ?OldGroupKey.fromJson(item)];
    } catch (_) {
      return const <OldGroupKey>[];
    }
  }

  static List<JoinRequestEntry> _requestEntries(List<JoinRequestRecord> requests) =>
      <JoinRequestEntry>[
        for (final q in requests)
          JoinRequestEntry()
            ..pubkey = q.pubkey
            ..at = q.at
            ..nickname = q.nickname
            ..viaKey = q.viaKey,
      ];

  @override
  Future<bool> setReaction(String roomId, String messageId, String reactor, String emoji) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      final row = await _isar.roomMessageRows.byMessageId(_cipher, messageId);
      if (row == null || row.roomId != roomId || row.type == RoomMessageType.hidden) return false;
      final current = _reactionsOf(row);
      if (emoji.isEmpty) {
        current.remove(reactor);
      } else {
        current[reactor] = emoji;
      }
      row.reactionsCipher = current.isEmpty ? null : _cipher.encryptText(jsonEncode(current));
      await _isar.roomMessageRows.putSealed(_cipher, row);
      return true;
    });
  }

  Map<String, String> _reactionsOf(RoomMessageRow row) {
    final out = <String, String>{};
    final json = _decryptOrNull(row.reactionsCipher);
    if (json == null) return out;
    try {
      final map = jsonDecode(json);
      if (map is Map) {
        map.forEach((k, v) {
          if (k is String && v is String) out[k] = v;
        });
      }
    } catch (_) {}
    return out;
  }

  @override
  Future<void> setSynced(List<String> roomIds, int unixSeconds) {
    return _write(() async {
      for (final id in roomIds) {
        final r = await _isar.rooms.byRoomId(_cipher, id);
        if (r == null || r.lastSyncAt >= unixSeconds) continue;
        await _isar.rooms.putSealed(_cipher, r..lastSyncAt = unixSeconds);
      }
    });
  }

  @override
  Future<bool> isEventProcessed(String eventId) async =>
      _isar.processedEvents.hasEvent(_cipher, eventId);

  @override
  Future<void> markEventProcessed(String eventId) {
    return _write(() => _isar.processedEvents.addEvent(_cipher, eventId, _now()));
  }

  @override
  Future<bool> isBlocked(String pubkey) => IsarDatabase.isBlocked(_isar, _cipher, pubkey);

  @override
  Future<bool> saveIncoming(RoomIncomingRecord record, {required bool countAsUnread}) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      if (await _isar.roomMessageRows.hasMessageId(_cipher, record.messageId)) return false;
      final room = await _isar.rooms.byRoomId(_cipher, record.roomId);
      if (room == null) return false;
      await _putIncoming(room, record, countAsUnread: countAsUnread);
      await _isar.rooms.putSealed(_cipher, room);
      return true;
    });
  }

  /// Inside a write: saves [record] and updates the summary of [room] (the
  /// caller puts [room]).
  Future<void> _putIncoming(
    Room room,
    RoomIncomingRecord record, {
    required bool countAsUnread,
  }) async {
    await _isar.roomMessageRows.putSealed(
      _cipher,
      RoomMessageRow()
        ..messageId = record.messageId
        ..roomId = record.roomId
        ..senderPubkey = record.senderPubkey
        ..fromMe = false
        ..type = record.type
        ..contentCipher = _cipher.encryptText(record.text)
        ..createdAt = record.createdAt
        ..storedAt = _now()
        ..status = MessageStatus.received
        ..replyTo = record.replyTo,
    );
    if (_isNotOlder(record.createdAt, room.lastMessageAt)) {
      _setSummary(
        room,
        record.messageId,
        record.text,
        record.createdAt,
        fromMe: false,
        status: MessageStatus.received,
        sender: record.senderPubkey,
        type: record.type,
      );
    }
    if (countAsUnread) room.unreadCount++;
  }

  @override
  Future<void> saveOutgoing(RoomOutgoingRecord record) {
    return _write(() async {
      if (await _isar.roomMessageRows.hasMessageId(_cipher, record.messageId)) return;
      final room = await _isar.rooms.byRoomId(_cipher, record.roomId);
      if (room == null) return;
      final status = record.status == MessageStatus.received
          ? MessageStatus.pending
          : record.status;
      await _isar.roomMessageRows.putSealed(
        _cipher,
        RoomMessageRow()
          ..messageId = record.messageId
          ..roomId = record.roomId
          ..senderPubkey = _me()
          ..fromMe = true
          ..type = record.type
          ..contentCipher = _cipher.encryptText(record.text)
          ..payloadCipher = _cipher.encryptText(record.payloadJson)
          ..transport = record.transport.index
          ..directPeer = record.directPeer
          ..wrapToKey = record.wrapToKey
          ..replyTo = record.replyTo
          ..createdAt = record.createdAt
          ..storedAt = _now()
          ..status = status,
      );
      if (record.type != RoomMessageType.hidden &&
          _isNotOlder(record.createdAt, room.lastMessageAt)) {
        _setSummary(
          room,
          record.messageId,
          record.text,
          record.createdAt,
          fromMe: true,
          status: status,
          sender: _me(),
          type: record.type,
        );
        await _isar.rooms.putSealed(_cipher, room);
      }
    });
  }

  @override
  Future<RoomOutgoingRecord?> getOutgoing(String messageId) async {
    final row = await _isar.roomMessageRows.byMessageId(_cipher, messageId);
    if (row == null || !row.fromMe) return null;
    return _toOutgoing(row);
  }

  @override
  Future<List<RoomOutgoingRecord>> pendingOutgoing() async {
    final rows =
        (await _isar.roomMessageRows.where().statusEqualTo(MessageStatus.pending).findAll())
            .openedWith(_cipher);
    final out = <RoomOutgoingRecord>[];
    for (final row in rows) {
      if (!row.fromMe) continue;
      final record = _toOutgoing(row);
      if (record != null) out.add(record);
    }
    out.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return out;
  }

  @override
  Future<void> updateOutgoingStatus(String messageId, MessageStatus status) {
    return _write(() async {
      final row = await _isar.roomMessageRows.byMessageId(_cipher, messageId);
      if (row == null || !row.fromMe || !_canMove(row.status, status)) return;
      row.status = status;
      await _isar.roomMessageRows.putSealed(_cipher, row);
      final room = await _isar.rooms.byRoomId(_cipher, row.roomId);
      if (room != null && room.lastMessageId == messageId) {
        await _isar.rooms.putSealed(_cipher, room..lastStatus = status);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Views for the screens
  // ---------------------------------------------------------------------------

  /// Every group and channel as chat-list rows (sorted by the caller).
  Stream<List<ChatSummary>> watchSummaries() {
    final previews = CipherTextCache(_cipher);
    return watchChanges(_roomsOrContactsChanged, (cancelled) async {
      final rows = await _isar.rooms.allOpened(_cipher);
      final texts = await previews.decryptAll(
        rows,
        (r) => r.id,
        (r) => r.lastMessageAt == null ? null : r.lastPreviewCipher,
        cancelled,
      );
      final names = await _nameResolver(rows);
      return <ChatSummary>[
        for (var i = 0; i < rows.length; i++) _toSummary(rows[i], texts[i], names),
      ];
    });
  }

  /// One group or channel, or null when it does not exist (left, deleted).
  Stream<RoomDetails?> watchRoom(String roomId) {
    return watchChanges(_roomsOrContactsChanged, (_) async {
      final row = await _isar.rooms.byRoomId(_cipher, roomId);
      if (row == null) return null;
      final names = await _nameResolver(<Room>[row]);
      return _toDetails(row, names);
    });
  }

  /// Messages of a room, oldest first (hidden invites left out).
  Stream<List<RoomMessage>> watchMessages(String roomId) {
    // Built again if the at-rest key was replaced (see the private chats).
    Query<RoomMessageRow>? built;
    var builtFor = -1;
    Query<RoomMessageRow> query() {
      if (built == null || builtFor != _cipher.keyVersion) {
        builtFor = _cipher.keyVersion;
        built = _isar.roomMessageRows
            .where()
            .roomIndexEqualToAnyCreatedAt(_cipher.roomIndex(roomId))
            .build();
      }
      return built!;
    }

    final texts = CipherTextCache(_cipher);
    return watchChanges(
      () => _merge(<Stream<void>>[
        query().watchLazy(fireImmediately: true),
        _isar.contacts.watchLazy(),
        _isar.rooms.watchLazy(),
      ]),
      (cancelled) async {
        final rows = await openSliced(
          (await query().findAll()).where((m) => m.type != RoomMessageType.hidden).toList(),
          (m) => m.openWith(_cipher, knownRoom: roomId),
          cancelled,
        );
        if (cancelled()) return const <RoomMessage>[];
        final decrypted = await texts.decryptAll(
          rows,
          (m) => m.id,
          (m) => m.contentCipher,
          cancelled,
        );
        if (cancelled()) return const <RoomMessage>[];
        final room = await _isar.rooms.byRoomId(_cipher, roomId);
        final names = await _nameResolver(room == null ? const <Room>[] : <Room>[room]);
        final me = _me();
        final list = <RoomMessage>[
          for (var i = 0; i < rows.length; i++)
            _toMessage(rows[i], decrypted[i] ?? '', room, names, me),
        ];
        // 26/11/2026: quoted messages and reactions.
        final byId = <String, RoomMessage>{for (final m in list) m.messageId: m};
        return <RoomMessage>[
          for (var i = 0; i < list.length; i++) _decorate(list[i], rows[i], byId, me),
        ];
      },
    );
  }

  /// True when [id] is a group or channel on this phone. One indexed read,
  /// synchronous (a tapped notification routes on it); false when the
  /// database is closed.
  bool isRoom(String id) {
    try {
      return _isar.rooms.byRoomIdSync(_cipher, id) != null;
    } catch (_) {
      return false;
    }
  }

  /// The group secret (to show the key) or null.
  Future<String?> secretOf(String roomId) async {
    final row = await _isar.rooms.byRoomId(_cipher, roomId);
    final cipher = row?.secretCipher;
    if (cipher == null) return null;
    try {
      return _cipher.decryptText(cipher);
    } on FormatException {
      return null;
    }
  }

  Future<void> markRead(String roomId) => _updateRoom(roomId, (r) {
    if (r.unreadCount == 0) return false;
    r.unreadCount = 0;
    return true;
  });

  Future<void> setFavorite(String roomId, bool value) => _updateRoom(roomId, (r) {
    if (r.isFavorite == value) return false;
    r.isFavorite = value;
    return true;
  });

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Stream<void> _roomsOrContactsChanged() => _merge(<Stream<void>>[
    _isar.rooms.watchLazy(fireImmediately: true),
    _isar.contacts.watchLazy(),
  ]);

  /// One stream of the events of [streams] (a watcher each, cancelled
  /// together).
  static Stream<void> _merge(List<Stream<void>> streams) {
    late final StreamController<void> controller;
    final subs = <StreamSubscription<void>>[];
    controller = StreamController<void>(
      onListen: () {
        for (final s in streams) {
          subs.add(s.listen(controller.add, onError: controller.addError));
        }
      },
      onPause: () {
        for (final s in subs) {
          s.pause();
        }
      },
      onResume: () {
        for (final s in subs) {
          s.resume();
        }
      },
      onCancel: () => Future.wait(<Future<void>>[for (final s in subs) s.cancel()]),
    );
    return controller.stream;
  }

  /// Names of the members of [rooms]: the contact's local name or nickname,
  /// else the nickname seen in the group, else "anonNNNN".
  Future<String Function(String)> _nameResolver(List<Room> rooms) async {
    final keys = <String>{
      for (final r in rooms) ...<String>[
        for (final m in r.members) m.pubkey,
        for (final q in r.joinRequests) q.pubkey,
      ],
    };
    final nicknames = <String, String?>{
      for (final r in rooms) ...<String, String?>{
        for (final q in r.joinRequests) q.pubkey: q.nickname,
        for (final m in r.members) m.pubkey: m.nickname,
      },
    };
    final contacts = keys.isEmpty
        ? const <Contact?>[]
        : await _isar.contacts.allByPubkey(_cipher, keys.toList());
    final byKey = <String, Contact>{for (final c in contacts.nonNulls) c.pubkey: c};
    final cache = <String, String>{};
    return (pubkey) => cache[pubkey] ??= () {
      final contact = byKey[pubkey];
      return displayNameFor(
        publicKeyHex: pubkey,
        localName: contact?.localName,
        peerNickname: contact?.peerNickname ?? nicknames[pubkey],
      );
    }();
  }

  ChatSummary _toSummary(Room r, String? preview, String Function(String) nameOf) {
    final hasMessage = r.lastMessageAt != null;
    String? text;
    if (hasMessage && preview != null) {
      final me = _me();
      if (r.lastType == RoomMessageType.system) {
        text = describeSystemLine(preview, me: me, nameOf: nameOf);
      } else if (r.kind == RoomKind.group && !r.lastFromMe && r.lastSenderPubkey != null) {
        text = '${nameOf(r.lastSenderPubkey!)}: $preview';
      } else {
        text = preview;
      }
    } else if (hasMessage) {
      text = l10n.couldNotDecryptThisMessage;
    }
    final showTick = r.lastFromMe && r.lastType == RoomMessageType.text;
    return ChatSummary(
      peerPubkey: r.roomId,
      displayName: r.name,
      lastMessageText: text,
      lastMessageAt: r.lastMessageAt,
      lastMessageFromMe: showTick,
      lastMessageStatus: hasMessage ? (showTick ? r.lastStatus : MessageStatus.received) : null,
      unreadCount: r.unreadCount,
      isFavorite: r.isFavorite,
      isBlocked: false,
      kind: r.kind == RoomKind.group ? ChatKind.group : ChatKind.channel,
      activityAt: r.lastMessageAt ?? r.joinedAt,
    );
  }

  RoomDetails _toDetails(Room r, String Function(String) nameOf) {
    final me = _me();
    final isGroup = r.kind == RoomKind.group;
    final owner = r.ownerPubkey;
    final members =
        <RoomMember>[
          if (isGroup && r.joinState == RoomJoinState.member)
            for (final m in r.members)
              if (m.active)
                RoomMember(
                  pubkey: m.pubkey,
                  displayName: m.pubkey == me ? l10n.you : nameOf(m.pubkey),
                  isMe: m.pubkey == me,
                  isOwner: m.pubkey == owner,
                ),
        ]..sort((a, b) {
          if (a.isMe != b.isMe) return a.isMe ? -1 : 1;
          if (a.isOwner != b.isOwner) return a.isOwner ? -1 : 1;
          return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
        });
    String shareCode;
    if (isGroup) {
      final secret = _decryptOrNull(r.secretCipher);
      shareCode = secret == null ? '' : GroupKeyCode.encode(secret);
    } else {
      shareCode = Nip19.encodeNpub(r.roomId);
    }
    return RoomDetails(
      roomId: r.roomId,
      kind: r.kind,
      name: r.name,
      about: r.about,
      isOwner: isGroup ? owner == me : r.secretCipher != null,
      shareCode: shareCode,
      members: members,
      isFavorite: r.isFavorite,
      joinState: r.joinState,
      ownerKnown: !isGroup || owner != null,
      keyEpoch: r.keyEpoch,
      joinRequests: <RoomMember>[
        if (isGroup && owner == me)
          for (final q in r.joinRequests)
            RoomMember(
              pubkey: q.pubkey,
              displayName: _requestName(q, nameOf),
              isMe: false,
              isOwner: false,
            ),
      ],
    );
  }

  /// The name of someone asking to join: a contact's name, else the
  /// nickname their app sent, else "anonNNNN".
  static String _requestName(JoinRequestEntry q, String Function(String) nameOf) {
    final known = nameOf(q.pubkey);
    final nickname = q.nickname;
    if (nickname != null && known == anonNameFor(q.pubkey)) return nickname;
    return known;
  }

  RoomMessage _toMessage(
    RoomMessageRow m,
    String text,
    Room? room,
    String Function(String) nameOf,
    String me,
  ) {
    final isChannel = room?.kind == RoomKind.channel;
    final shown = m.type == RoomMessageType.system
        ? describeSystemLine(text, me: me, nameOf: nameOf)
        : text;
    return RoomMessage(
      messageId: m.messageId,
      roomId: m.roomId,
      senderPubkey: m.senderPubkey,
      senderName: isChannel ? (room?.name ?? '') : (m.fromMe ? l10n.you : nameOf(m.senderPubkey)),
      fromMe: m.fromMe,
      text: shown,
      createdAt: m.createdAt,
      status: m.status,
      type: m.type,
    );
  }

  RoomMessage _decorate(
    RoomMessage m,
    RoomMessageRow row,
    Map<String, RoomMessage> byId,
    String me,
  ) {
    final target = row.replyTo;
    if (target == null && row.reactionsCipher == null) return m;
    ReplyPreview? reply;
    if (target != null) {
      final quoted = byId[target];
      reply = quoted == null
          ? ReplyPreview(text: l10n.replyMissing, senderName: '', fromMe: false, missing: true)
          : ReplyPreview(text: quoted.text, senderName: quoted.senderName, fromMe: quoted.fromMe);
    }
    return RoomMessage(
      messageId: m.messageId,
      roomId: m.roomId,
      senderPubkey: m.senderPubkey,
      senderName: m.senderName,
      fromMe: m.fromMe,
      text: m.text,
      createdAt: m.createdAt,
      status: m.status,
      type: m.type,
      replyTo: target,
      reply: reply,
      reactions: MessageReactions.summarize(_reactionsOf(row), me),
    );
  }

  RoomRecord _toRecord(Room r) => RoomRecord(
    roomId: r.roomId,
    kind: r.kind,
    name: r.name,
    about: r.about,
    secretHex: _decryptOrNull(r.secretCipher),
    ownerPubkey: r.ownerPubkey,
    joinedAt: r.joinedAt,
    lastSyncAt: r.lastSyncAt,
    infoAt: r.infoAt,
    keyEpoch: r.keyEpoch,
    keySetAt: r.keySetAt,
    oldKeys: _decryptOldKeys(r.oldKeysCipher),
    joinState: r.joinState,
    joinRequests: <JoinRequestRecord>[
      for (final q in r.joinRequests)
        JoinRequestRecord(pubkey: q.pubkey, at: q.at, nickname: q.nickname, viaKey: q.viaKey),
    ],
    members: <RoomMemberRecord>[
      for (final m in r.members)
        RoomMemberRecord(
          pubkey: m.pubkey,
          active: m.active,
          changedAt: m.changedAt,
          nickname: m.nickname,
        ),
    ],
  );

  RoomOutgoingRecord? _toOutgoing(RoomMessageRow row) {
    final payload = _decryptOrNull(row.payloadCipher);
    if (payload == null) return null;
    final transport = row.transport >= 0 && row.transport < RoomTransport.values.length
        ? RoomTransport.values[row.transport]
        : RoomTransport.group;
    return RoomOutgoingRecord(
      messageId: row.messageId,
      roomId: row.roomId,
      text: _decryptOrNull(row.contentCipher) ?? '',
      createdAt: row.createdAt,
      payloadJson: payload,
      transport: transport,
      type: row.type,
      directPeer: row.directPeer,
      status: row.status,
      wrapToKey: row.wrapToKey,
      replyTo: row.replyTo,
    );
  }

  String? _decryptOrNull(List<int>? data) {
    if (data == null) return null;
    try {
      return _cipher.decryptText(data);
    } on FormatException {
      return null;
    }
  }

  void _setSummary(
    Room room,
    String messageId,
    String text,
    DateTime at, {
    required bool fromMe,
    required MessageStatus status,
    required String sender,
    required RoomMessageType type,
  }) {
    room
      ..lastMessageAt = at
      ..lastPreviewCipher = _cipher.encryptText(
        type == RoomMessageType.system ? text : chatPreviewOf(text),
      )
      ..lastFromMe = fromMe
      ..lastStatus = status
      ..lastMessageId = messageId
      ..lastSenderPubkey = sender
      ..lastType = type;
  }

  static bool _isNotOlder(DateTime at, DateTime? current) =>
      current == null || !at.isBefore(current);

  /// pending -> sent / failed, failed -> pending / sent.
  static bool _canMove(MessageStatus from, MessageStatus to) {
    if (from == to) return false;
    switch (from) {
      case MessageStatus.pending:
        return to == MessageStatus.sent || to == MessageStatus.failed;
      case MessageStatus.failed:
        return to == MessageStatus.pending || to == MessageStatus.sent;
      case MessageStatus.sent:
      case MessageStatus.legacyDelivered:
      case MessageStatus.received:
      case MessageStatus.legacyExpired:
        return false;
    }
  }

  Future<void> _updateRoom(String roomId, bool Function(Room) change) {
    return _write(() async {
      final room = await _isar.rooms.byRoomId(_cipher, roomId);
      if (room == null || !change(room)) return;
      await _isar.rooms.putSealed(_cipher, room);
    });
  }

  Future<void> _write(Future<void> Function() change) {
    return IsarDatabase.writeUnlessWiped<void>(_isar, change, skipped: null);
  }
}
