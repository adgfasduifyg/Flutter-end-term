part of 'room_engine.dart';

/// Subscriptions and receiving group wraps and channel events.
extension _Receiving on RoomEngine {
  // --- subscriptions ---

  void _afterRoomsChanged() {
    if (!_roomsChanged.isClosed) _roomsChanged.add(null);
    unawaited(_resubscribe());
  }

  /// (Re)subscribes to the wraps of every group (current key, plus old keys
  /// still read for members) and the posts of every followed channel. Runs
  /// after each room change, one at a time.
  Future<void> _resubscribe() {
    return _subscribing = _subscribing
        .then((_) async {
          final generation = _generation;
          final pool = _pool;
          if (!_isCurrent(generation) || pool == null) return;
          List<RoomRecord> rooms;
          try {
            rooms = await _store.rooms();
          } catch (_) {
            return;
          }
          if (!_isCurrent(generation)) return;
          final now = _nowSeconds();
          final groups = <RoomRecord>[];
          final channels = <RoomRecord>[];
          final keys = <String, _GroupKey>{};
          final current = <String, NostrKeyPair>{};
          for (final room in rooms) {
            if (room.kind == RoomKind.group && room.secretHex != null) {
              final listening =
                  room.joinState == RoomJoinState.member || room.joinState == RoomJoinState.pending;
              if (!listening) continue;
              try {
                final pair = NostrKeyPair.fromPrivateKey(room.secretHex!);
                current[room.roomId] = pair;
                keys[pair.publicKeyHex] = _GroupKey(room.roomId, pair);
                groups.add(room);
              } catch (_) {
                // A damaged secret: the group cannot be read.
                continue;
              }
              if (room.joinState != RoomJoinState.member) continue;
              for (final old in room.oldKeys) {
                if (old.until <= now) continue;
                try {
                  final pair = NostrKeyPair.fromPrivateKey(old.secretHex);
                  keys.putIfAbsent(pair.publicKeyHex, () => _GroupKey(room.roomId, pair));
                } catch (_) {}
              }
            } else if (room.kind == RoomKind.channel && room.secretHex == null) {
              channels.add(room);
            }
          }
          _groupKeys
            ..clear()
            ..addAll(keys);
          _currentKeys
            ..clear()
            ..addAll(current);
          _followed = <String>{for (final c in channels) c.roomId};

          final oldGroup = _groupSubId;
          final oldChannel = _channelSubId;
          _groupSubId = null;
          _channelSubId = null;
          if (oldGroup != null) pool.unsubscribe(oldGroup);
          if (oldChannel != null) pool.unsubscribe(oldChannel);

          if (groups.isNotEmpty) {
            final ids = <String>[for (final g in groups) g.roomId];
            final targets = keys.keys.toList();
            late final String subId;
            subId = pool.subscribe(
              _groupFilters(targets, _groupSince(groups)),
              // Each new wrap's signature is checked once, before unwrapping.
              verifySignatures: false,
              allPages: true,
              onEvent: (event, _) => _enqueue(() => _handleGroupWrap(event, generation)),
              onEose: (relayUrl) {
                if (!_isCurrent(generation)) return;
                pool.updateFilters(
                  subId,
                  _groupFilters(targets, _nowSeconds() - RoomEngine.groupLookbackSeconds),
                  relayUrl: relayUrl,
                );
              },
              onAllDone: () {
                final at = _nowSeconds();
                _enqueue(() async {
                  if (_isCurrent(generation)) await _store.setSynced(ids, at);
                });
              },
            );
            _groupSubId = subId;
          }

          if (channels.isNotEmpty) {
            final ids = <String>[for (final c in channels) c.roomId];
            late final String subId;
            subId = pool.subscribe(
              _channelFilters(ids, _channelSince(channels)),
              allPages: true,
              onEvent: (event, _) => _enqueue(() => _handleChannelEvent(event, generation)),
              onEose: (relayUrl) {
                if (!_isCurrent(generation)) return;
                pool.updateFilters(
                  subId,
                  _channelFilters(ids, _nowSeconds() - RoomEngine.channelLookbackSeconds),
                  relayUrl: relayUrl,
                );
              },
              onAllDone: () {
                final at = _nowSeconds();
                _enqueue(() async {
                  if (_isCurrent(generation)) await _store.setSynced(ids, at);
                });
              },
            );
            _channelSubId = subId;
          }
        })
        .catchError((Object _) {});
  }

  /// Groups: from each group's last sync minus the wrap time shift (from
  /// when it was joined for a new one), never before the receive window
  /// (72 h): group wraps expire on the relays.
  int _groupSince(List<RoomRecord> rooms) {
    final now = _nowSeconds();
    var since = now;
    for (final room in rooms) {
      final base = room.lastSyncAt > 0
          ? min(room.lastSyncAt, now)
          : room.joinedAt.millisecondsSinceEpoch ~/ 1000;
      since = min(since, base);
    }
    return max(
      since - RoomEngine.groupLookbackSeconds,
      now - RoomEngine.receiveWindow.inSeconds - RoomEngine.maxClockSkew.inSeconds,
    );
  }

  /// Channels (26/11/2026): posts never expire, so a newly followed channel
  /// reads its whole history (since 0); a followed one from its last sync
  /// minus the clock drift margin.
  int _channelSince(List<RoomRecord> rooms) {
    final now = _nowSeconds();
    var since = now;
    for (final room in rooms) {
      if (room.lastSyncAt <= 0) return 0;
      since = min(since, min(room.lastSyncAt, now));
    }
    return max(0, since - RoomEngine.channelLookbackSeconds);
  }

  /// True when [event] (a group wrap) is older than the [receiveWindow] or
  /// past its NIP-40 expiration: it is ignored.
  bool _isOutsideReceiveWindow(NostrEvent event) {
    final now = _nowSeconds();
    final oldest = now - RoomEngine.receiveWindow.inSeconds - RoomEngine.maxClockSkew.inSeconds;
    if (event.createdAt < oldest) return true;
    return _isExpired(event);
  }

  /// NIP-40: clients ignore events past their expiration.
  bool _isExpired(NostrEvent event) {
    final expiration = GiftWrap.expirationOf(event);
    return expiration != null && expiration <= _nowSeconds();
  }

  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) async {
      try {
        await task();
      } catch (_) {
        // One bad event must not stop the queue.
      }
    });
  }

  // --- receiving ---

  Future<void> _handleGroupWrap(NostrEvent wrap, int generation) async {
    if (!_isCurrent(generation) || wrap.kind != NostrKinds.giftWrap) return;
    final targets = wrap.tagValues('p').where(_groupKeys.containsKey).toList();
    if (targets.isEmpty) return;
    if (_isOutsideReceiveWindow(wrap)) return;
    if (await _store.isEventProcessed(wrap.id)) return;
    if (!_isCurrent(generation)) return;
    if (wrap.sig == null || !wrap.verify()) return;
    for (final target in targets) {
      final key = _groupKeys[target];
      if (key == null) continue;
      final UnwrappedRumor opened;
      try {
        opened = GiftWrap.unwrap(wrap, key.keys, wrapVerified: true);
      } on FormatException {
        continue;
      }
      await _onGroupRumor(key.roomId, opened.rumor, opened.senderPubkey, generation, target);
      break;
    }
    if (_isCurrent(generation)) await _store.markEventProcessed(wrap.id);
  }

  /// A rumor of group [roomId] from [sender], found in a wrap to the group
  /// key [viaKey].
  ///
  /// Rules since 26/11/2026 (groups with a known owner): a phone waiting for
  /// approval stores nothing but the owner's answer; messages are kept only
  /// from members the owner admitted, and only from the moment this phone
  /// was admitted ([RoomRecord.joinedAt]); only the owner's info, add,
  /// decline, remove and rekey events count; join requests go to the owner.
  Future<void> _onGroupRumor(
    String roomId,
    NostrEvent rumor,
    String sender,
    int generation,
    String viaKey,
  ) async {
    final me = _keys.publicKeyHex;
    // Our own messages come back from the relays: already stored.
    if (sender == me) return;
    if (await _store.isBlocked(sender)) return;
    // A rumor written for another group must not be replayed into this one.
    final h = rumor.tagValue(groupTag);
    if (h != null && h.trim().toLowerCase() != roomId) return;
    if (!_isCurrent(generation)) return;
    final room = await _store.room(roomId);
    if (room == null || room.kind != RoomKind.group) return;
    final createdAt = _clampedTime(rumor.createdAt);
    final at = createdAt.millisecondsSinceEpoch ~/ 1000;
    final nickname = cleanRoomText(rumor.tagValue(hahaNameTag), MessagingEngine.maxNicknameLength);
    final owner = room.ownerPubkey;
    final managed = owner != null;
    final fromOwner = managed && sender == owner;
    final members = room.activeMembers;
    final isMember = room.joinState == RoomJoinState.member;
    final joinedAt = room.joinedAt.millisecondsSinceEpoch ~/ 1000;
    final beforeJoin = rumor.createdAt < joinedAt - RoomEngine.joinSlack.inSeconds;

    if (rumor.kind == RoomKinds.groupMessage) {
      final tooLong = rumor.content.length > RoomEngine.maxTextLength * 4;
      if (rumor.content.trim().isEmpty || tooLong) return;
      // Waiting, refused or removed: nothing is shown.
      if (!isMember) return;
      // Written before this phone was admitted: not for us to see.
      if (managed && beforeJoin) return;
      if (managed) {
        // Only people the owner admitted may write.
        if (!members.contains(sender) && !fromOwner) return;
        if (nickname != null) {
          await _store.updateMember(
            roomId,
            sender,
            active: true,
            changedAt: at,
            nickname: nickname,
          );
        }
      } else {
        await _store.updateMember(roomId, sender, active: true, changedAt: at, nickname: nickname);
      }
      await _saveAndEmit(
        RoomIncomingRecord(
          messageId: rumor.id,
          roomId: roomId,
          senderPubkey: sender,
          text: rumor.content,
          createdAt: createdAt,
          senderNickname: nickname,
          replyTo: replyTargetOf(rumor),
        ),
        RoomKind.group,
        countAsUnread: _openRoom != roomId,
      );
      return;
    }
    if (rumor.kind == NostrKinds.reaction) {
      // 26/11/2026: same rules as a message.
      if (!isMember) return;
      if (managed && (beforeJoin || (!members.contains(sender) && !fromOwner))) return;
      final target = rumor.tagValue('e')?.trim().toLowerCase();
      final emoji = rumor.content.trim();
      if (target == null || !Hex.isLowercase(target, 64) || !isValidReaction(emoji)) return;
      await _store.setReaction(roomId, target, sender, emoji);
      return;
    }
    if (rumor.kind != RoomKinds.groupEvent) return;
    final event = GroupEvent.parse(rumor.content);
    if (event == null) return;

    if (!managed) {
      // Old open group (no known owner): the rules from before.
      if (!isMember) return;
      await _onOpenGroupEvent(room, event, rumor, sender, createdAt, at, nickname);
      return;
    }

    switch (event.type) {
      case GroupEventType.info:
        if (!fromOwner) return;
        await _store.updateRoomInfo(roomId, name: event.name, about: event.about, infoAt: at);
        if (nickname != null) {
          await _store.updateMember(
            roomId,
            sender,
            active: true,
            changedAt: at,
            nickname: nickname,
          );
        }
        // Names the owner knows, for members still shown as "anonNNNN".
        final known = <String, String?>{for (final m in room.members) m.pubkey: m.nickname};
        for (final entry in event.names.entries) {
          if (entry.key == me || !members.contains(entry.key)) continue;
          if (known[entry.key] != null) continue;
          await _store.updateMember(
            roomId,
            entry.key,
            active: true,
            changedAt: at,
            nickname: entry.value,
          );
        }
      case GroupEventType.join:
      case GroupEventType.request:
        // Only the owner's phone keeps requests; members ignore them.
        if (owner != me || !isMember) return;
        if (members.contains(sender)) return;
        final requests = <JoinRequestRecord>[
          for (final q in room.joinRequests)
            if (q.pubkey != sender) q,
          JoinRequestRecord(pubkey: sender, at: at, nickname: nickname, viaKey: viaKey),
        ];
        // The line first: a screen that sees the request also sees the line.
        await _saveAndEmit(
          RoomIncomingRecord(
            messageId: rumor.id,
            roomId: roomId,
            senderPubkey: sender,
            text: SystemLine('request', actor: sender).toJson(),
            createdAt: createdAt,
            type: RoomMessageType.system,
            senderNickname: nickname,
          ),
          RoomKind.group,
          // The owner is told: someone waits for an answer.
          countAsUnread: _openRoom != roomId,
        );
        await _store.updateGroup(roomId, joinRequests: requests);
      case GroupEventType.leave:
        if (owner == me && room.joinRequests.any((q) => q.pubkey == sender)) {
          // Someone gave up waiting.
          await _store.updateGroup(
            roomId,
            joinRequests: room.joinRequests.where((q) => q.pubkey != sender).toList(),
          );
        }
        if (!isMember || !members.contains(sender)) return;
        // The line first: a screen that sees the member gone also sees why.
        await _saveLine(roomId, rumor.id, createdAt, SystemLine('leave', actor: sender));
        await _store.updateMember(roomId, sender, active: false, changedAt: at);
        if (owner == me) {
          // The one who left keeps the key: the group gets a new one.
          final fresh = await _store.room(roomId);
          if (fresh != null) await _rotateKey(fresh, members: fresh.activeMembers);
        }
      case GroupEventType.add:
        if (!fromOwner || !isMember) return;
        for (final m in event.members) {
          await _store.updateMember(roomId, m, active: true, changedAt: at);
        }
        // "X đã thêm bạn": the invite or the approval already said so.
        if (event.members.every((m) => m == me)) return;
        await _saveLine(
          roomId,
          rumor.id,
          createdAt,
          SystemLine('add', actor: sender, members: event.members),
        );
      case GroupEventType.decline:
        if (!fromOwner || !event.members.contains(me)) return;
        if (room.joinState != RoomJoinState.pending) return;
        await _store.updateGroup(roomId, joinState: RoomJoinState.declined);
        await _saveLine(roomId, rumor.id, createdAt, SystemLine('declined', actor: sender));
        _afterRoomsChanged();
      case GroupEventType.remove:
        if (!fromOwner) return;
        if (event.members.contains(me)) {
          if (room.joinState != RoomJoinState.member) return;
          await _store.updateGroup(roomId, joinState: RoomJoinState.removed);
          await _saveLine(roomId, rumor.id, createdAt, SystemLine('removedMe', actor: sender));
          _afterRoomsChanged();
          return;
        }
        if (!isMember) return;
        await _saveLine(
          roomId,
          rumor.id,
          createdAt,
          SystemLine('remove', actor: sender, members: event.members),
        );
        for (final m in event.members) {
          await _store.updateMember(roomId, m, active: false, changedAt: at);
        }
      case GroupEventType.rekey:
        if (!fromOwner || !isMember || beforeJoin) return;
        await _saveLine(roomId, rumor.id, createdAt, SystemLine('rekey', actor: sender));
      case GroupEventType.dissolve:
        // 28/11/2026: the owner deleted the group: read only from now on,
        // messages kept, our own wraps deleted from the relays.
        if (!fromOwner) return;
        if (!isMember && room.joinState != RoomJoinState.pending) return;
        await _store.updateGroup(roomId, joinState: RoomJoinState.dissolved);
        await _saveLine(roomId, rumor.id, createdAt, SystemLine('dissolved', actor: sender));
        _afterRoomsChanged();
        unawaited(_deleteDissolvedWraps(generation));
    }
  }

  /// Group events of an old group without a known owner: anyone with the
  /// key joins, adds and writes (the rules before 26/11/2026).
  Future<void> _onOpenGroupEvent(
    RoomRecord room,
    GroupEvent event,
    NostrEvent rumor,
    String sender,
    DateTime createdAt,
    int at,
    String? nickname,
  ) async {
    final roomId = room.roomId;
    switch (event.type) {
      case GroupEventType.info:
        await _store.updateRoomInfo(roomId, name: event.name, about: event.about, infoAt: at);
        await _store.updateMember(roomId, sender, active: true, changedAt: at, nickname: nickname);
        for (final m in event.members) {
          await _store.updateMember(roomId, m, active: true, changedAt: at);
        }
      case GroupEventType.join:
      case GroupEventType.request:
        await _store.updateMember(roomId, sender, active: true, changedAt: at, nickname: nickname);
        await _saveLine(roomId, rumor.id, createdAt, SystemLine('join', actor: sender));
      case GroupEventType.leave:
        await _store.updateMember(roomId, sender, active: false, changedAt: at);
        await _saveLine(roomId, rumor.id, createdAt, SystemLine('leave', actor: sender));
      case GroupEventType.add:
        await _store.updateMember(roomId, sender, active: true, changedAt: at, nickname: nickname);
        for (final m in event.members) {
          await _store.updateMember(roomId, m, active: true, changedAt: at);
        }
        await _saveLine(
          roomId,
          rumor.id,
          createdAt,
          SystemLine('add', actor: sender, members: event.members),
        );
      case GroupEventType.decline:
      case GroupEventType.remove:
      case GroupEventType.rekey:
      case GroupEventType.dissolve:
        break;
    }
  }

  Future<void> _handleChannelEvent(NostrEvent event, int generation) async {
    if (!_isCurrent(generation)) return;
    final roomId = event.pubkey;
    if (!_followed.contains(roomId)) return;
    if (event.kind == RoomKinds.channelMetadata) {
      final metadata = ChannelMetadata.parse(event.content);
      if (metadata == null) return;
      await _store.updateRoomInfo(
        roomId,
        name: metadata.name,
        about: metadata.about,
        infoAt: event.createdAt,
      );
      return;
    }
    if (event.kind != RoomKinds.channelPost) return;
    // Channel posts never expire since 26/11/2026; a post from before that
    // still carries a NIP-40 expiry and is ignored once it passed. A post
    // already stored stays on the phone even when the relays delete it.
    if (_isExpired(event)) return;
    if (event.content.trim().isEmpty || event.content.length > RoomEngine.maxTextLength * 4) return;
    await _saveAndEmit(
      RoomIncomingRecord(
        messageId: event.id,
        roomId: roomId,
        senderPubkey: roomId,
        text: event.content,
        createdAt: _clampedTime(event.createdAt),
      ),
      RoomKind.channel,
      countAsUnread: _openRoom != roomId,
    );
  }

  Future<void> _saveLine(String roomId, String id, DateTime at, SystemLine line) async {
    await _saveAndEmit(
      RoomIncomingRecord(
        messageId: id,
        roomId: roomId,
        senderPubkey: line.actor ?? '',
        text: line.toJson(),
        createdAt: at,
        type: RoomMessageType.system,
      ),
      RoomKind.group,
      countAsUnread: false,
    );
  }

  Future<void> _saveAndEmit(
    RoomIncomingRecord record,
    RoomKind kind, {
    required bool countAsUnread,
  }) async {
    final saved = await _store.saveIncoming(record, countAsUnread: countAsUnread);
    if (!saved) return;
    _emit(
      RoomIncoming(
        roomId: record.roomId,
        kind: kind,
        messageId: record.messageId,
        senderPubkey: record.senderPubkey,
        senderNickname: record.senderNickname,
        text: record.text,
        type: record.type,
        countedAsUnread: countAsUnread,
      ),
    );
  }

  void _emit(RoomIncoming message) {
    if (!_incomingController.isClosed) _incomingController.add(message);
  }
}
