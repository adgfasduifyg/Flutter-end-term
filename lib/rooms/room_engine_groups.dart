part of 'room_engine.dart';

/// Module 4: private groups. Since 26/11/2026 the owner (creator) runs the
/// group: only the owner adds and removes members, people who join with the
/// key wait for the owner's approval, and every change of members gives the
/// group a new key ([_rotateKey]), so a removed member cannot read new
/// messages and an added member cannot read old ones. Groups without a known
/// owner (joined with a key before anything was found on the relays) keep
/// the old open rules.
extension _Groups on RoomEngine {
  /// Creates a group named [name] with this phone as owner, sends its info
  /// to the group and an invite with the key to each of [members]. Works
  /// offline (everything waits as pending). Returns the group id.
  Future<String> _createGroup({
    required String name,
    String? about,
    List<String> members = const <String>[],
  }) async {
    final cleanName = cleanRoomText(name, maxRoomNameLength);
    if (cleanName == null) throw ArgumentError(l10n.giveTheGroupAName);
    final cleanAbout = cleanRoomText(about, maxRoomAboutLength);
    final others = _cleanMembers(members);
    final groupKeys = NostrKeyPair.generate();
    final roomId = groupKeys.publicKeyHex;
    final nowSeconds = _nowSeconds();
    final all = <String>[_keys.publicKeyHex, ...others];
    await _store.createRoom(
      RoomRecord(
        roomId: roomId,
        kind: RoomKind.group,
        name: cleanName,
        about: cleanAbout,
        secretHex: groupKeys.privateKeyHex,
        ownerPubkey: _keys.publicKeyHex,
        joinedAt: _fromSeconds(nowSeconds),
        infoAt: nowSeconds,
        keySetAt: nowSeconds,
        members: <RoomMemberRecord>[
          for (final m in all) RoomMemberRecord(pubkey: m, active: true, changedAt: nowSeconds),
        ],
      ),
    );
    _setGroupKey(roomId, groupKeys);
    await _queueGroupEvent(
      roomId,
      GroupEvent(type: GroupEventType.info, name: cleanName, about: cleanAbout, members: all),
      const SystemLine('created'),
    );
    await _queueInvites(roomId, groupKeys.privateKeyHex, cleanName, cleanAbout, others, all);
    _afterRoomsChanged();
    return roomId;
  }

  /// Adds [members] to the group (owner only; anyone in an old group
  /// without a known owner). The group gets a new key that every member,
  /// old and new, receives in a private invite. Members already active are
  /// skipped. Returns the number of people added.
  Future<int> _addMembers(String roomId, List<String> members) async {
    final room = await _requireGroup(roomId);
    if (room.joinState != RoomJoinState.member) throw StateError(l10n.groupNotMember);
    final managed = room.ownerPubkey != null;
    if (managed && room.ownerPubkey != _keys.publicKeyHex) {
      throw StateError(l10n.groupOwnerOnly);
    }
    final active = room.activeMembers;
    final added = _cleanMembers(members).where((m) => !active.contains(m)).toList();
    if (added.isEmpty) return 0;
    if (active.length + added.length > maxGroupMembers) {
      throw ArgumentError(l10n.aGroupHasAtMostMembers(maxGroupMembers));
    }
    if (!managed) {
      // Old open group: invite with the key in use, like before.
      final nowSeconds = _nowSeconds();
      for (final m in added) {
        await _store.updateMember(roomId, m, active: true, changedAt: nowSeconds);
      }
      final all = <String>[...active, ...added];
      await _queueGroupEvent(
        roomId,
        GroupEvent(type: GroupEventType.add, members: added),
        SystemLine('add', actor: _keys.publicKeyHex, members: added),
      );
      await _queueInvites(roomId, room.secretHex!, room.name, room.about, added, all);
      return added.length;
    }
    // Requests of the people added are answered by the add.
    final requests = room.joinRequests.where((q) => !added.contains(q.pubkey)).toList();
    if (requests.length != room.joinRequests.length) {
      await _store.updateGroup(roomId, joinRequests: requests);
    }
    await _rotateKey(room, members: <String>{...active, ...added}, added: added);
    return added.length;
  }

  /// Owner: admits [pubkey], who joined with the key and asked. The group
  /// gets a new key; the new member gets it in a private invite and sees
  /// the messages written from now on only.
  Future<void> _approveJoin(String roomId, String pubkey) async {
    final room = await _requireOwnedGroup(roomId);
    final key = pubkey.trim().toLowerCase();
    String? nickname;
    for (final q in room.joinRequests) {
      if (q.pubkey == key) nickname = q.nickname;
    }
    final requests = room.joinRequests.where((q) => q.pubkey != key).toList();
    await _store.updateGroup(roomId, joinRequests: requests);
    if (room.activeMembers.contains(key)) return;
    if (room.activeMembers.length + 1 > maxGroupMembers) {
      throw ArgumentError(l10n.aGroupHasAtMostMembers(maxGroupMembers));
    }
    // Keep the nickname the request carried (the request is gone now).
    if (nickname != null) {
      await _store.updateMember(
        roomId,
        key,
        active: true,
        changedAt: _nowSeconds(),
        nickname: nickname,
      );
    }
    await _rotateKey(room, members: <String>{...room.activeMembers, key}, added: <String>[key]);
  }

  /// Owner: refuses the request of [pubkey]. They are told on the key they
  /// hold; when that is the current key, the group gets a new one, so they
  /// cannot read anything with it.
  Future<void> _declineJoin(String roomId, String pubkey) async {
    final room = await _requireOwnedGroup(roomId);
    final key = pubkey.trim().toLowerCase();
    JoinRequestRecord? request;
    for (final q in room.joinRequests) {
      if (q.pubkey == key) request = q;
    }
    final requests = room.joinRequests.where((q) => q.pubkey != key).toList();
    await _store.updateGroup(roomId, joinRequests: requests);
    final current = _currentKeyPubkey(room);
    final via = request?.viaKey ?? current;
    await _queueGroupEvent(
      roomId,
      GroupEvent(type: GroupEventType.decline, members: <String>[key]),
      null,
      wrapToKey: via,
    );
    if (via == current) {
      await _rotateKey(room, members: room.activeMembers);
    }
  }

  /// Owner: removes [pubkey] from the group. They are told with the key in
  /// use, then the group gets a new key sent to the remaining members only.
  Future<void> _removeMember(String roomId, String pubkey) async {
    final room = await _requireOwnedGroup(roomId);
    final key = pubkey.trim().toLowerCase();
    if (key == _keys.publicKeyHex) throw ArgumentError(l10n.groupCannotRemoveSelf);
    if (!room.activeMembers.contains(key)) return;
    await _queueGroupEvent(
      roomId,
      GroupEvent(type: GroupEventType.remove, members: <String>[key]),
      SystemLine('remove', actor: _keys.publicKeyHex, members: <String>[key]),
      wrapToKey: _currentKeyPubkey(room),
    );
    await _rotateKey(room, members: room.activeMembers.difference(<String>{key}));
  }

  /// Owner: gives the group a new key now, with the same members.
  Future<void> _rotateGroupKey(String roomId) async {
    final room = await _requireOwnedGroup(roomId);
    await _rotateKey(room, members: room.activeMembers, rekeyLine: true);
  }

  /// Makes a new group key (epoch + 1) for [members] (the whole member list,
  /// this phone included). The old key is kept for reading for
  /// [RoomEngine.oldKeyGrace], so messages members wrote before they got the
  /// new key still arrive. The info (name, members) goes to the group under
  /// the new key, then a private invite with the new key to each member.
  Future<void> _rotateKey(
    RoomRecord room, {
    required Set<String> members,
    List<String> added = const <String>[],
    bool rekeyLine = false,
  }) async {
    final roomId = room.roomId;
    final now = _nowSeconds();
    final me = _keys.publicKeyHex;
    final newKeys = NostrKeyPair.generate();
    final epoch = room.keyEpoch + 1;
    final oldKeys = <OldGroupKey>[
      for (final k in room.oldKeys)
        if (k.until > now) k,
      if (room.secretHex != null)
        OldGroupKey(secretHex: room.secretHex!, until: now + RoomEngine.oldKeyGrace.inSeconds),
    ];
    final everyone = <String>{me, ...members};
    for (final m in everyone) {
      await _store.updateMember(roomId, m, active: true, changedAt: now);
    }
    for (final m in room.activeMembers.difference(everyone)) {
      await _store.updateMember(roomId, m, active: false, changedAt: now);
    }
    await _store.updateGroup(
      roomId,
      secretHex: newKeys.privateKeyHex,
      keyEpoch: epoch,
      oldKeys: oldKeys,
      keySetAt: now,
    );
    for (final k in oldKeys) {
      try {
        final pair = NostrKeyPair.fromPrivateKey(k.secretHex);
        _groupKeys[pair.publicKeyHex] = _GroupKey(roomId, pair);
      } catch (_) {
        // A damaged old key is simply not read.
      }
    }
    _setGroupKey(roomId, newKeys);
    final all = <String>[me, ...everyone.where((m) => m != me)];
    final names = _memberNames(room, everyone);
    await _queueGroupEvent(
      roomId,
      GroupEvent(
        type: GroupEventType.info,
        name: room.name,
        about: room.about,
        members: all,
        names: names,
      ),
      null,
    );
    if (added.isNotEmpty) {
      await _queueGroupEvent(
        roomId,
        GroupEvent(type: GroupEventType.add, members: added),
        SystemLine('add', actor: me, members: added),
      );
    }
    if (rekeyLine) {
      await _queueGroupEvent(
        roomId,
        const GroupEvent(type: GroupEventType.rekey),
        SystemLine('rekey', actor: me),
      );
    }
    await _queueInvites(
      roomId,
      newKeys.privateKeyHex,
      room.name,
      room.about,
      all.where((m) => m != me).toList(),
      all,
      epoch: epoch,
      names: names,
    );
    await _store.updateRoomInfo(roomId, infoAt: now);
    _afterRoomsChanged();
  }

  /// 28/11/2026: owner: a new key for every owned group whose key is at
  /// least [RoomEngine.groupKeyLifetime] old (same members, no line in the
  /// chat). Groups made before keep their key until their first check.
  Future<int> _rotateDueKeys(int generation) async {
    var rotated = 0;
    try {
      final rooms = await _store.rooms();
      final now = _nowSeconds();
      for (final room in rooms) {
        if (!_isCurrent(generation)) return rotated;
        if (room.kind != RoomKind.group || room.ownerPubkey != _keys.publicKeyHex) continue;
        if (room.joinState != RoomJoinState.member || room.secretHex == null) continue;
        if (room.keySetAt == 0) {
          // Before 28/11/2026: start counting now.
          await _store.updateGroup(room.roomId, keySetAt: now);
          continue;
        }
        if (now - room.keySetAt < RoomEngine.groupKeyLifetime.inSeconds) continue;
        await _rotateKey(room, members: room.activeMembers);
        rotated++;
      }
    } catch (_) {
      // Tried again at the next check.
    }
    return rotated;
  }

  /// 28/11/2026: owner: deletes the group for everyone. The group is read
  /// only from now on (on this phone at once, on the members' phones when
  /// they get the `dissolve` event); our own wraps are deleted from the
  /// relays ([_deleteDissolvedWraps]); messages stay on every phone.
  Future<void> _dissolveGroup(String roomId) async {
    final room = await _requireOwnedGroup(roomId);
    final current = _currentKeyPubkey(room);
    await _store.updateGroup(roomId, joinState: RoomJoinState.dissolved, joinRequests: const []);
    // Told under the current key, and under the key people still waiting
    // for an answer hold.
    final targets = <String>{
      current,
      for (final q in room.joinRequests)
        if (q.viaKey != null) q.viaKey!,
    };
    var first = true;
    for (final target in targets) {
      await _queueGroupEvent(
        roomId,
        const GroupEvent(type: GroupEventType.dissolve),
        first ? SystemLine('dissolved', actor: _keys.publicKeyHex) : null,
        wrapToKey: target,
      );
      first = false;
    }
    _afterRoomsChanged();
    if (_pool != null) unawaited(_deleteDissolvedWraps(_generation));
  }

  /// 28/11/2026: asks the relays to delete our own wraps of every dissolved
  /// group (NIP-09 kind 5, signed by each wrap's one-time key). Wraps whose
  /// deletion a relay accepted are forgotten; the others are tried again at
  /// the next connection, until they expire anyway (72 h).
  Future<void> _deleteDissolvedWraps(int generation) async {
    try {
      final rooms = await _store.rooms();
      final now = _nowSeconds();
      for (final room in rooms) {
        if (!_isCurrent(generation)) return;
        if (room.kind != RoomKind.group || room.joinState != RoomJoinState.dissolved) continue;
        final wraps = await _store.sentWraps(room.roomId, now);
        final done = <String>{};
        for (final (wrapId, secret) in wraps) {
          final pool = _pool;
          if (!_isCurrent(generation) || pool == null) break;
          final NostrKeyPair key;
          try {
            key = NostrKeyPair.fromPrivateKey(secret);
          } catch (_) {
            done.add(wrapId);
            continue;
          }
          final deletion = NostrEvent.signed(
            keys: key,
            kind: NostrKinds.deletion,
            tags: <List<String>>[
              <String>['e', wrapId],
              <String>['k', '${NostrKinds.giftWrap}'],
            ],
            content: '',
            createdAt: now,
          );
          if (await pool.publish(deletion, timeout: _sendTimeout)) done.add(wrapId);
        }
        if (done.isNotEmpty) await _store.removeSentWraps(room.roomId, done);
      }
    } catch (_) {
      // Tried again at the next connection.
    }
  }

  /// Owner: sends the group info again under the current key when the last
  /// one is older than [RoomEngine.infoRefreshAge], so it never expires on
  /// the relays (NIP-40, 72 h) and people joining with the key still see
  /// the group's name, owner and members.
  Future<void> _refreshGroupInfo(int generation) async {
    try {
      final rooms = await _store.rooms();
      final now = _nowSeconds();
      for (final room in rooms) {
        if (!_isCurrent(generation)) return;
        if (room.kind != RoomKind.group || room.ownerPubkey != _keys.publicKeyHex) continue;
        if (room.joinState != RoomJoinState.member || room.secretHex == null) continue;
        if (now - room.infoAt < RoomEngine.infoRefreshAge.inSeconds) continue;
        final all = <String>[
          _keys.publicKeyHex,
          ...room.activeMembers.where((m) => m != _keys.publicKeyHex),
        ];
        await _queueGroupEvent(
          room.roomId,
          GroupEvent(type: GroupEventType.info, name: room.name, about: room.about, members: all),
          null,
        );
        await _store.updateRoomInfo(room.roomId, infoAt: now);
      }
    } catch (_) {
      // Tried again at the next start.
    }
  }

  /// What the relays know about the group with [secretHex]: id, name,
  /// owner, members. [found] is false when nothing was found (or the phone
  /// is offline).
  Future<RoomPreview> _previewGroup(String secretHex) async {
    final groupKeys = NostrKeyPair.fromPrivateKey(secretHex);
    final keyId = groupKeys.publicKeyHex;
    final pool = _pool;
    final rumors = <({NostrEvent rumor, String sender})>[];
    if (pool != null) {
      final result = await pool.query(<Map<String, dynamic>>[
        <String, dynamic>{
          'kinds': <int>[NostrKinds.giftWrap],
          '#p': <String>[keyId],
          'limit': RoomEngine.previewWrapLimit,
        },
      ], timeout: RoomEngine.previewTimeout);
      for (final wrap in result.events.take(RoomEngine.previewWrapLimit)) {
        if (wrap.kind != NostrKinds.giftWrap || wrap.sig == null || !wrap.verify()) continue;
        try {
          final opened = GiftWrap.unwrap(wrap, groupKeys, wrapVerified: true);
          rumors.add((rumor: opened.rumor, sender: opened.senderPubkey));
        } on FormatException {
          continue;
        }
      }
    }
    rumors.sort((a, b) => a.rumor.createdAt.compareTo(b.rumor.createdAt));
    // The group id is in the "h" tag (it stays the first key's public key
    // when the key changes); a group that never changed key has id = key.
    final ids = <String, int>{};
    for (final r in rumors) {
      final h = r.rumor.tagValue(groupTag)?.trim().toLowerCase();
      if (h != null && isValidPublicKeyHex(h)) ids[h] = (ids[h] ?? 0) + 1;
    }
    var roomId = keyId;
    if (ids.isNotEmpty) {
      roomId = (ids.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    }
    final existing = await _store.room(roomId) ?? await _store.room(keyId);
    String? owner;
    String? name;
    String? about;
    var infoAt = 0;
    final changes = <String, ({bool active, int at})>{};
    void change(String pubkey, bool active, int at) {
      final known = changes[pubkey];
      if (known == null || at >= known.at) changes[pubkey] = (active: active, at: at);
    }

    for (final r in rumors) {
      final at = r.rumor.createdAt;
      final h = r.rumor.tagValue(groupTag)?.trim().toLowerCase();
      if (h != null && h != roomId) continue;
      if (r.rumor.kind == RoomKinds.groupMessage) {
        if (owner == null) change(r.sender, true, at);
        continue;
      }
      if (r.rumor.kind != RoomKinds.groupEvent) continue;
      final event = GroupEvent.parse(r.rumor.content);
      if (event == null) continue;
      switch (event.type) {
        case GroupEventType.info:
          // The creator is whoever sent the first info; later info only
          // counts from them.
          owner ??= r.sender;
          if (r.sender != owner) continue;
          name = event.name ?? name;
          about = event.about ?? about;
          infoAt = at;
          for (final m in event.members) {
            change(m, true, at);
          }
        case GroupEventType.leave:
          change(r.sender, false, at);
        case GroupEventType.add:
          if (owner != null && r.sender != owner) continue;
          for (final m in event.members) {
            change(m, true, at);
          }
        case GroupEventType.remove:
          if (owner != null && r.sender != owner) continue;
          for (final m in event.members) {
            change(m, false, at);
          }
        case GroupEventType.join:
          if (owner == null) change(r.sender, true, at);
        case GroupEventType.request:
        case GroupEventType.decline:
        case GroupEventType.rekey:
        case GroupEventType.dissolve:
          break;
      }
    }
    final members = <String>[
      for (final e in changes.entries)
        if (e.value.active) e.key,
    ];
    return RoomPreview(
      roomId: roomId,
      kind: RoomKind.group,
      name: existing?.name ?? name ?? l10n.group,
      about: existing?.about ?? about,
      memberCount: members.length,
      found: existing != null || rumors.isNotEmpty,
      alreadyJoined: existing != null,
      ownerPubkey: owner,
      memberPubkeys: members,
      infoAt: infoAt,
    );
  }

  /// Joins the group with [secretHex] (from a shared key or QR code).
  /// [preview] (from [previewGroup]) gives the id, name, owner and members.
  /// With a known owner this phone asks to be admitted (a `request` to the
  /// group) and stays [RoomJoinState.pending]: nothing is shown or sent
  /// until the owner approves. Returns the group id.
  Future<String> _joinGroup(String secretHex, RoomPreview preview) async {
    final groupKeys = NostrKeyPair.fromPrivateKey(secretHex);
    final keyId = groupKeys.publicKeyHex;
    final roomId = preview.roomId;
    if (roomId != keyId && preview.ownerPubkey == null) {
      throw ArgumentError(l10n.theGroupKeyDoesNotMatch);
    }
    if (await _store.room(roomId) != null) return roomId;
    final nowSeconds = _nowSeconds();
    final owner = preview.ownerPubkey;
    final managed = owner != null && owner != _keys.publicKeyHex;
    final members = <String>{...preview.memberPubkeys, if (!managed) _keys.publicKeyHex};
    final created = await _store.createRoom(
      RoomRecord(
        roomId: roomId,
        kind: RoomKind.group,
        name: cleanRoomText(preview.name, maxRoomNameLength) ?? l10n.group,
        about: cleanRoomText(preview.about, maxRoomAboutLength),
        secretHex: groupKeys.privateKeyHex,
        ownerPubkey: owner,
        joinedAt: _fromSeconds(nowSeconds),
        infoAt: preview.infoAt,
        joinState: managed ? RoomJoinState.pending : RoomJoinState.member,
        members: <RoomMemberRecord>[
          for (final m in members)
            RoomMemberRecord(
              pubkey: m,
              active: true,
              changedAt: m == _keys.publicKeyHex ? nowSeconds : preview.infoAt,
            ),
        ],
      ),
    );
    if (!created) return roomId;
    _setGroupKey(roomId, groupKeys);
    if (managed) {
      await _queueGroupEvent(
        roomId,
        const GroupEvent(type: GroupEventType.request),
        const SystemLine('requested'),
      );
    } else {
      await _queueGroupEvent(
        roomId,
        const GroupEvent(type: GroupEventType.join),
        const SystemLine('joined'),
      );
    }
    _afterRoomsChanged();
    return roomId;
  }

  /// Tells the group that this phone leaves (best effort, waits at most the
  /// send timeout) and deletes the group and its messages from the phone.
  Future<void> _leaveGroup(String roomId) async {
    final room = await _store.room(roomId);
    if (room == null) return;
    if (room.kind != RoomKind.group) throw ArgumentError(l10n.notAGroup);
    final pool = _pool;
    final stillIn =
        room.joinState == RoomJoinState.member || room.joinState == RoomJoinState.pending;
    if (pool != null && room.secretHex != null && stillIn) {
      try {
        final rumor = _groupRumor(
          roomId,
          RoomKinds.groupEvent,
          const GroupEvent(type: GroupEventType.leave).toJson(),
          _nowSeconds(),
        );
        final wrap = GiftWrap.wrap(
          rumor: rumor,
          sender: _keys,
          recipientPubkey: _currentKeyPubkey(room),
          now: _clock(),
          // A group wrap: read by every member, so it only expires.
          shareWrapKey: false,
        );
        await pool.publish(wrap, timeout: _sendTimeout);
      } catch (_) {
        // Leaving still works on this phone.
      }
    }
    await _deleteRoom(roomId);
  }

  /// Rumor handler for [RoomKinds.groupInvite], a private message from
  /// [sender]: an invite to a new group, or (from the owner of a group we
  /// are in or waiting for) the group's new key with the member list.
  Future<void> _handleInvite(NostrEvent rumor, String sender) async {
    if (_disposed || rumor.kind != RoomKinds.groupInvite) return;
    final invite = GroupInvite.parse(rumor.content);
    if (invite == null) return;
    // Someone blocked in the private chats cannot add us to groups either.
    if (await _store.isBlocked(sender)) return;
    final NostrKeyPair groupKeys;
    final String roomId;
    try {
      groupKeys = NostrKeyPair.fromPrivateKey(invite.secretHex);
      roomId = invite.groupId;
    } catch (_) {
      return;
    }
    final me = _keys.publicKeyHex;
    final existing = await _store.room(roomId);
    if (existing != null) {
      await _applyNewKey(existing, invite, groupKeys, rumor, sender);
      return;
    }
    // A new group: only its owner (or, in an invite without owner, the
    // sender) adds people.
    final owner = invite.ownerPubkey ?? sender;
    if (owner != sender) return;
    final nowSeconds = _nowSeconds();
    final at = min(rumor.createdAt, nowSeconds);
    final members = <String>{...invite.members, sender, me};
    final line = SystemLine('invited', actor: sender).toJson();
    final names = invite.names;
    final countAsUnread = _openRoom != roomId;
    final created = await _store.createRoom(
      RoomRecord(
        roomId: roomId,
        kind: RoomKind.group,
        name: invite.name,
        about: invite.about,
        secretHex: invite.secretHex,
        ownerPubkey: owner,
        // Messages written before the invite are not shown.
        joinedAt: _fromSeconds(at),
        infoAt: at,
        keyEpoch: invite.epoch,
        members: <RoomMemberRecord>[
          for (final m in members)
            RoomMemberRecord(pubkey: m, active: true, changedAt: at, nickname: names[m]),
        ],
      ),
      // "X đã thêm bạn vào nhóm", saved with the room.
      firstLine: RoomIncomingRecord(
        messageId: rumor.id,
        roomId: roomId,
        senderPubkey: sender,
        text: line,
        createdAt: _fromSeconds(at),
        type: RoomMessageType.system,
      ),
      countAsUnread: countAsUnread,
    );
    if (!created) return;
    _setGroupKey(roomId, groupKeys);
    _emit(
      RoomIncoming(
        roomId: roomId,
        kind: RoomKind.group,
        messageId: rumor.id,
        senderPubkey: sender,
        text: line,
        type: RoomMessageType.system,
        countedAsUnread: countAsUnread,
      ),
    );
    _afterRoomsChanged();
  }

  /// The owner sent the group's new key (a key change, or the approval of
  /// this phone's request). Older epochs and keys from anyone but the owner
  /// are ignored. [invite]'s members are the whole member list.
  Future<void> _applyNewKey(
    RoomRecord room,
    GroupInvite invite,
    NostrKeyPair groupKeys,
    NostrEvent rumor,
    String sender,
  ) async {
    if (room.kind != RoomKind.group) return;
    final owner = room.ownerPubkey;
    if (owner == null || sender != owner) return;
    final me = _keys.publicKeyHex;
    final wasPending = room.joinState == RoomJoinState.pending;
    if (!wasPending && invite.epoch <= room.keyEpoch) return;
    if (room.joinState == RoomJoinState.removed || room.joinState == RoomJoinState.declined) {
      return;
    }
    if (!invite.members.contains(me)) return;
    if (room.secretHex == invite.secretHex) return;
    final now = _nowSeconds();
    final at = min(rumor.createdAt, now);
    final oldKeys = <OldGroupKey>[
      for (final k in room.oldKeys)
        if (k.until > now) k,
      // A waiting phone's key must not show it the group's past messages.
      if (room.secretHex != null && !wasPending)
        OldGroupKey(secretHex: room.secretHex!, until: now + RoomEngine.oldKeyGrace.inSeconds),
    ];
    final listed = <String>{...invite.members, owner};
    for (final m in listed) {
      await _store.updateMember(
        room.roomId,
        m,
        active: true,
        changedAt: at,
        nickname: invite.names[m],
      );
    }
    for (final m in room.activeMembers.difference(listed)) {
      await _store.updateMember(room.roomId, m, active: false, changedAt: at);
    }
    await _store.updateGroup(
      room.roomId,
      secretHex: invite.secretHex,
      keyEpoch: invite.epoch,
      oldKeys: oldKeys,
      joinState: RoomJoinState.member,
      // Admitted now: what was written before is not shown.
      joinedAt: wasPending ? _fromSeconds(at) : null,
    );
    if (wasPending) {
      _groupKeys.removeWhere((_, k) => k.roomId == room.roomId);
      await _saveLine(
        room.roomId,
        rumor.id,
        _fromSeconds(at),
        SystemLine('approved', actor: sender),
      );
    }
    _setGroupKey(room.roomId, groupKeys);
    _afterRoomsChanged();
  }

  // --- helpers ---

  /// Nicknames of [members] known on this phone (ours included), sent in
  /// the group info and invites.
  Map<String, String> _memberNames(RoomRecord room, Set<String> members) {
    final names = <String, String>{};
    for (final m in room.members) {
      final nick = m.nickname;
      if (nick != null && members.contains(m.pubkey)) names[m.pubkey] = nick;
    }
    final mine = cleanRoomText(_nickname?.call(), maxMemberNameLength);
    if (mine != null) names[_keys.publicKeyHex] = mine;
    for (final q in room.joinRequests) {
      final nick = q.nickname;
      if (nick != null && members.contains(q.pubkey)) names.putIfAbsent(q.pubkey, () => nick);
    }
    return names;
  }

  Future<RoomRecord> _requireOwnedGroup(String roomId) async {
    final room = await _requireGroup(roomId);
    if (room.ownerPubkey != _keys.publicKeyHex) throw StateError(l10n.groupOwnerOnly);
    if (room.joinState != RoomJoinState.member) throw StateError(l10n.groupNotMember);
    return room;
  }

  /// Public key of the group's current key.
  String _currentKeyPubkey(RoomRecord room) {
    final known = _currentKeys[room.roomId];
    if (known != null) return known.publicKeyHex;
    final secret = room.secretHex;
    if (secret != null) {
      try {
        return NostrKeyPair.fromPrivateKey(secret).publicKeyHex;
      } catch (_) {}
    }
    return room.roomId;
  }

  /// [keys] is the current key of [roomId] from now on (older keys stay
  /// readable until they are dropped at the next subscription change).
  void _setGroupKey(String roomId, NostrKeyPair keys) {
    _currentKeys[roomId] = keys;
    _groupKeys[keys.publicKeyHex] = _GroupKey(roomId, keys);
  }
}
