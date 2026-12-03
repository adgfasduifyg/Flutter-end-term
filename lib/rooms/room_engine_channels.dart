part of 'room_engine.dart';

/// Module 4: public channels (create, preview, follow, remove).
extension _Channels on RoomEngine {
  // --- channels ---

  /// Creates a channel owned by this phone and publishes its name and
  /// description (kind 0). Returns the channel id (its public key).
  Future<String> _createChannel({required String name, String? about}) async {
    final cleanName = cleanRoomText(name, maxRoomNameLength);
    if (cleanName == null) throw ArgumentError(l10n.giveTheChannelAName);
    final cleanAbout = cleanRoomText(about, maxRoomAboutLength);
    final channelKeys = NostrKeyPair.generate();
    final roomId = channelKeys.publicKeyHex;
    final nowSeconds = _nowSeconds();
    await _store.createRoom(
      RoomRecord(
        roomId: roomId,
        kind: RoomKind.channel,
        name: cleanName,
        about: cleanAbout,
        secretHex: channelKeys.privateKeyHex,
        joinedAt: _fromSeconds(nowSeconds),
        infoAt: nowSeconds,
      ),
    );
    final metadata = NostrEvent.signed(
      keys: channelKeys,
      kind: RoomKinds.channelMetadata,
      tags: const <List<String>>[],
      content: ChannelMetadata(name: cleanName, about: cleanAbout).toJson(),
      createdAt: nowSeconds,
    );
    await _queueOutgoing(
      RoomOutgoingRecord(
        messageId: metadata.id,
        roomId: roomId,
        text: const SystemLine('channelCreated').toJson(),
        createdAt: _fromSeconds(nowSeconds),
        payloadJson: jsonEncode(metadata.toJson()),
        transport: RoomTransport.channel,
        type: RoomMessageType.system,
      ),
    );
    _afterRoomsChanged();
    return roomId;
  }

  /// Name and description of the channel [channelPubkey] from the relays.
  Future<RoomPreview> _previewChannel(String channelPubkey) async {
    final roomId = channelPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(roomId)) throw ArgumentError(l10n.invalidChannelCode);
    final existing = await _store.room(roomId);
    NostrEvent? newest;
    final pool = _pool;
    if (pool != null) {
      final result = await pool.query(<Map<String, dynamic>>[
        <String, dynamic>{
          'kinds': <int>[RoomKinds.channelMetadata],
          'authors': <String>[roomId],
          'limit': 1,
        },
      ], timeout: RoomEngine.previewTimeout);
      for (final event in result.events) {
        if (event.kind != RoomKinds.channelMetadata || event.pubkey != roomId) continue;
        if (newest == null || event.createdAt > newest.createdAt) newest = event;
      }
    }
    final metadata = newest == null ? null : ChannelMetadata.parse(newest.content);
    return RoomPreview(
      roomId: roomId,
      kind: RoomKind.channel,
      name: existing?.name ?? metadata?.name ?? Nip19.shortNpub(Nip19.encodeNpub(roomId)),
      about: existing?.about ?? metadata?.about,
      found: existing != null || metadata != null,
      alreadyJoined: existing != null,
      infoAt: newest?.createdAt ?? 0,
    );
  }

  /// Follows the channel of [preview] (from [previewChannel]).
  Future<String> _followChannel(RoomPreview preview) async {
    final roomId = preview.roomId;
    if (!isValidPublicKeyHex(roomId)) throw ArgumentError(l10n.invalidChannelCode);
    if (roomId == _keys.publicKeyHex) {
      throw ArgumentError(l10n.thisIsYourOwnPublicKey2);
    }
    if (await _store.room(roomId) != null) return roomId;
    final nowSeconds = _nowSeconds();
    final created = await _store.createRoom(
      RoomRecord(
        roomId: roomId,
        kind: RoomKind.channel,
        name: cleanRoomText(preview.name, maxRoomNameLength) ?? l10n.channel,
        about: cleanRoomText(preview.about, maxRoomAboutLength),
        joinedAt: _fromSeconds(nowSeconds),
        infoAt: preview.infoAt,
      ),
    );
    if (!created) return roomId;
    await _store.saveIncoming(
      RoomIncomingRecord(
        messageId: 'followed-$roomId-$nowSeconds',
        roomId: roomId,
        senderPubkey: _keys.publicKeyHex,
        text: const SystemLine('followed').toJson(),
        // The moment of following: the channel's older posts (its whole
        // history, posts never expire) arrive above this line.
        createdAt: _fromSeconds(nowSeconds),
        type: RoomMessageType.system,
      ),
      countAsUnread: false,
    );
    _afterRoomsChanged();
    return roomId;
  }

  /// Stops following (or, for an own channel, deletes it from this phone;
  /// its public posts stay on the relays).
  Future<void> _removeChannel(String roomId) async {
    final room = await _store.room(roomId);
    if (room == null) return;
    if (room.kind != RoomKind.channel) throw ArgumentError(l10n.notAChannel);
    await _deleteRoom(roomId);
  }
}
