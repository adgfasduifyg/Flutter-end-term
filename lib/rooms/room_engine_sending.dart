part of 'room_engine.dart';

/// Sending group messages, channel posts, group events and invites.
extension _Sending on RoomEngine {
  // --- messages ---

  /// Saves [text] as pending in the group or own channel [roomId] and sends
  /// it in the background. Returns the message id. A followed channel
  /// cannot be posted to.
  Future<String> _sendText(String roomId, String text, {String? replyTo}) async {
    if (text.trim().isEmpty) throw ArgumentError(l10n.emptyMessage);
    if (text.length > RoomEngine.maxTextLength) throw ArgumentError(l10n.messageTooLong);
    final room = await _store.room(roomId);
    if (room == null) throw StateError(l10n.groupOrChannelNotFound);
    final secret = room.secretHex;
    if (secret == null) throw StateError(l10n.onlyTheChannelOwnerCanPost);
    var createdAt = _nowSeconds();

    if (room.kind == RoomKind.channel) {
      final channelKeys = NostrKeyPair.fromPrivateKey(secret);
      // Channel posts never expire (26/11/2026): a channel is a feed that
      // new followers read from the start. No NIP-40 tag.
      NostrEvent post() => NostrEvent.signed(
        keys: channelKeys,
        kind: RoomKinds.channelPost,
        tags: const <List<String>>[],
        content: text,
        createdAt: createdAt,
      );
      var event = post();
      while (await _store.getOutgoing(event.id) != null) {
        createdAt++;
        event = post();
      }
      await _queueOutgoing(
        RoomOutgoingRecord(
          messageId: event.id,
          roomId: roomId,
          text: text,
          createdAt: _fromSeconds(createdAt),
          payloadJson: jsonEncode(event.toJson()),
          transport: RoomTransport.channel,
        ),
      );
      return event.id;
    }

    if (room.joinState != RoomJoinState.member) throw StateError(l10n.groupNotMember);
    final nickname = cleanRoomText(_nickname?.call(), MessagingEngine.maxNicknameLength);
    final reply = replyTo != null && Hex.isLowercase(replyTo, 64) ? replyTo : null;
    NostrEvent rumor() => _groupRumor(
      roomId,
      RoomKinds.groupMessage,
      text,
      createdAt,
      nickname: nickname,
      replyTo: reply,
    );
    var event = rumor();
    if (!GiftWrap.fitsInWrap(event)) throw ArgumentError(l10n.messageTooLong);
    while (await _store.getOutgoing(event.id) != null) {
      createdAt++;
      event = rumor();
    }
    await _queueOutgoing(
      RoomOutgoingRecord(
        messageId: event.id,
        roomId: roomId,
        text: text,
        createdAt: _fromSeconds(createdAt),
        payloadJson: jsonEncode(event.toJson()),
        transport: RoomTransport.group,
        wrapToKey: _currentKeyPubkey(room),
        replyTo: reply,
      ),
    );
    return event.id;
  }

  /// 26/11/2026: our reaction to [messageId] in group [roomId] (empty takes
  /// it back). Saved at once; the kind 7 rumor waits as a hidden outgoing
  /// row until a relay accepts it, like group events.
  Future<void> _sendReaction(String roomId, String messageId, String emoji) async {
    if (!Hex.isLowercase(messageId, 64) || !isValidReaction(emoji)) {
      throw ArgumentError(l10n.messageNotFound);
    }
    final room = await _store.room(roomId);
    if (room == null || room.kind != RoomKind.group) throw StateError(l10n.groupNotFound);
    if (room.joinState != RoomJoinState.member) throw StateError(l10n.groupNotMember);
    if (!await _store.setReaction(roomId, messageId, _keys.publicKeyHex, emoji)) {
      throw ArgumentError(l10n.messageNotFound);
    }
    var createdAt = _nowSeconds();
    NostrEvent rumor() => NostrEvent.rumor(
      pubkey: _keys.publicKeyHex,
      kind: NostrKinds.reaction,
      tags: <List<String>>[
        <String>[groupTag, roomId],
        <String>['e', messageId],
      ],
      content: emoji,
      createdAt: createdAt,
    );
    var event = rumor();
    while (await _store.getOutgoing(event.id) != null) {
      createdAt++;
      event = rumor();
    }
    await _queueOutgoing(
      RoomOutgoingRecord(
        messageId: event.id,
        roomId: roomId,
        text: '',
        createdAt: _fromSeconds(createdAt),
        payloadJson: jsonEncode(event.toJson()),
        transport: RoomTransport.group,
        type: RoomMessageType.hidden,
        wrapToKey: _currentKeyPubkey(room),
      ),
    );
  }

  /// Sends a failed message again (same event, same id).
  Future<void> _retry(String messageId) async {
    final record = await _store.getOutgoing(messageId);
    if (record == null || record.status != MessageStatus.failed) return;
    await _store.updateOutgoingStatus(messageId, MessageStatus.pending);
    if (_pool != null) unawaited(_deliver(messageId, _generation));
  }

  // --- sending ---

  NostrEvent _groupRumor(
    String roomId,
    int kind,
    String content,
    int createdAt, {
    String? nickname,
    String? replyTo,
  }) => NostrEvent.rumor(
    pubkey: _keys.publicKeyHex,
    kind: kind,
    tags: <List<String>>[
      <String>[groupTag, roomId],
      if (nickname != null) <String>[hahaNameTag, nickname],
      if (replyTo != null) <String>['e', replyTo, '', 'reply'],
    ],
    content: content,
    createdAt: createdAt,
  );

  /// Queues [event] for the group, wrapped to [wrapToKey] (default: the
  /// group's key now). [line] is the system line shown for it; null keeps
  /// it hidden (group info).
  Future<void> _queueGroupEvent(
    String roomId,
    GroupEvent event,
    SystemLine? line, {
    String? wrapToKey,
  }) async {
    String? target = wrapToKey ?? _currentKeys[roomId]?.publicKeyHex;
    if (target == null) {
      final room = await _store.room(roomId);
      if (room != null) target = _currentKeyPubkey(room);
    }
    final nickname = cleanRoomText(_nickname?.call(), MessagingEngine.maxNicknameLength);
    var createdAt = _nowSeconds();
    var rumor = _groupRumor(
      roomId,
      RoomKinds.groupEvent,
      event.toJson(),
      createdAt,
      nickname: nickname,
    );
    while (await _store.getOutgoing(rumor.id) != null) {
      createdAt++;
      rumor = _groupRumor(
        roomId,
        RoomKinds.groupEvent,
        event.toJson(),
        createdAt,
        nickname: nickname,
      );
    }
    await _queueOutgoing(
      RoomOutgoingRecord(
        messageId: rumor.id,
        roomId: roomId,
        text: line?.toJson() ?? '',
        createdAt: _fromSeconds(createdAt),
        payloadJson: jsonEncode(rumor.toJson()),
        transport: RoomTransport.group,
        type: line == null ? RoomMessageType.hidden : RoomMessageType.system,
        wrapToKey: target,
      ),
    );
  }

  /// One hidden outgoing invite per member (sent as a private message).
  Future<void> _queueInvites(
    String roomId,
    String secretHex,
    String name,
    String? about,
    List<String> invitees,
    List<String> members, {
    int epoch = 0,
    Map<String, String> names = const <String, String>{},
  }) async {
    if (invitees.isEmpty) return;
    final room = await _store.room(roomId);
    final content = GroupInvite(
      secretHex: secretHex,
      name: name,
      about: about,
      ownerPubkey: room?.ownerPubkey,
      members: members,
      roomId: roomId,
      epoch: epoch,
      names: names,
    ).toJson();
    for (final peer in invitees) {
      var createdAt = _nowSeconds();
      NostrEvent rumor() => NostrEvent.rumor(
        pubkey: _keys.publicKeyHex,
        kind: RoomKinds.groupInvite,
        tags: <List<String>>[
          <String>['p', peer],
        ],
        content: content,
        createdAt: createdAt,
      );
      var event = rumor();
      while (await _store.getOutgoing(event.id) != null) {
        createdAt++;
        event = rumor();
      }
      await _queueOutgoing(
        RoomOutgoingRecord(
          messageId: event.id,
          roomId: roomId,
          text: '',
          createdAt: _fromSeconds(createdAt),
          payloadJson: jsonEncode(event.toJson()),
          transport: RoomTransport.direct,
          type: RoomMessageType.hidden,
          directPeer: peer,
        ),
      );
    }
  }

  Future<void> _queueOutgoing(RoomOutgoingRecord record) async {
    await _store.saveOutgoing(record);
    if (_pool != null) unawaited(_deliver(record.messageId, _generation));
  }

  Future<void> _resendPending(int generation) async {
    try {
      final pending = await _store.pendingOutgoing();
      for (final record in pending) {
        if (!_isCurrent(generation)) return;
        unawaited(_deliver(record.messageId, generation));
      }
    } catch (_) {
      // Tried again on the next reconnect.
    }
  }

  Future<void> _deliver(String messageId, int generation) async {
    final inFlight = _inFlight;
    if (!_isCurrent(generation) || !inFlight.add(messageId)) return;
    RoomOutgoingRecord? record;
    try {
      record = await _store.getOutgoing(messageId);
      if (record == null || record.status != MessageStatus.pending) return;
      final pool = _pool;
      if (!_isCurrent(generation) || pool == null) return;
      final decoded = jsonDecode(record.payloadJson);
      if (decoded is! Map<String, dynamic>) throw const FormatException('Bad payload');
      final event = NostrEvent.fromJson(decoded);
      final bool accepted;
      switch (record.transport) {
        case RoomTransport.group:
          var target = record.wrapToKey;
          if (target == null) {
            final room = await _store.room(record.roomId);
            target = room == null ? record.roomId : _currentKeyPubkey(room);
          }
          // 28/11/2026: the one-time key is kept on this phone only, so
          // that deleting the group can delete this wrap from the relays.
          final oneTime = NostrKeyPair.generate();
          final wrap = GiftWrap.wrap(
            rumor: event,
            sender: _keys,
            recipientPubkey: target,
            now: _clock(),
            // Every member reads this wrap: the first one must not be able
            // to delete it for the others. It only expires (72 h, NIP-40).
            shareWrapKey: false,
            oneTimeKey: oneTime,
          );
          accepted = await pool.publish(wrap, timeout: _sendTimeout);
          if (accepted) {
            final until = GiftWrap.expirationOf(wrap) ?? wrap.createdAt + GiftWrap.lifetimeSeconds;
            final room = await _store.room(record.roomId);
            if (room != null && room.joinState != RoomJoinState.dissolved) {
              await _store.addSentWrap(record.roomId, wrap.id, oneTime.privateKeyHex, until);
            }
          }
        case RoomTransport.channel:
          accepted = await pool.publish(event, timeout: _sendTimeout);
        case RoomTransport.direct:
          final peer = record.directPeer;
          if (peer == null) throw const FormatException('No recipient');
          accepted = await _sendDirect(peer, event);
      }
      if (!_isCurrent(generation)) return;
      if (accepted) {
        await _store.updateOutgoingStatus(messageId, MessageStatus.sent);
      } else if (record.type == RoomMessageType.text) {
        await _store.updateOutgoingStatus(messageId, MessageStatus.failed);
      }
      // Group events and invites stay pending: sent again on reconnect.
    } catch (_) {
      // A stored payload that cannot be sent will never go out.
      if (_isCurrent(generation) && record?.type == RoomMessageType.text) {
        try {
          await _store.updateOutgoingStatus(messageId, MessageStatus.failed);
        } catch (_) {}
      }
    } finally {
      inFlight.remove(messageId);
    }
  }
}
