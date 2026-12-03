import '../domain/message_status.dart';
import '../domain/room_models.dart';

/// Storage used by the room engine (module 4: groups and channels).
/// Plain-text API: the Isar implementation encrypts texts, payloads and
/// secrets before saving. Tests use an in-memory implementation.
///
/// Kept free of Flutter imports so the engine runs in plain Dart tests.
abstract class RoomStore {
  /// Every group and channel on this phone.
  Future<List<RoomRecord>> rooms();
  Future<RoomRecord?> room(String roomId);

  /// Saves a new room, with [firstLine] (counted as unread when
  /// [countAsUnread]) in the same write, so the chat list never shows the
  /// room without it. Returns false (and changes nothing) if a room with
  /// this id already exists.
  Future<bool> createRoom(
    RoomRecord room, {
    RoomIncomingRecord? firstLine,
    bool countAsUnread = false,
  });

  /// Deletes the room and its messages.
  Future<void> deleteRoom(String roomId);

  /// Name and description from a newer group info or channel metadata
  /// (created at [infoAt], unix seconds). Ignored when not newer than the
  /// one applied before. Null keeps the current value.
  Future<void> updateRoomInfo(String roomId, {String? name, String? about, required int infoAt});

  /// A member joined (or was added, or wrote) or left at [changedAt] (unix
  /// seconds). A change older than the last one known for that member is
  /// ignored, so events arriving out of order end in the right state.
  /// [nickname] (from "haha_name") replaces the stored one when given.
  /// Returns true when the member list changed.
  Future<bool> updateMember(
    String roomId,
    String pubkey, {
    required bool active,
    required int changedAt,
    String? nickname,
  });

  /// Module 4 (26/11/2026): changes the group key and where this phone
  /// stands. Only the given values change. [secretHex] replaces the current
  /// key, [oldKeys] the list of previous keys still read, [joinedAt] the
  /// time from which messages are shown (an admitted member does not see
  /// what was written before), [joinRequests] the owner's waiting list.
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
  });

  /// 28/11/2026: remembers our own group wrap [wrapId] (signed by the
  /// one-time key [oneTimeSecretHex]) until [until] (its expiry), so that
  /// deleting the group can ask the relays to delete it.
  Future<void> addSentWrap(String roomId, String wrapId, String oneTimeSecretHex, int until);

  /// Our own group wraps of [roomId] not expired at [now]: (id, secret).
  Future<List<(String, String)>> sentWraps(String roomId, int now);

  /// Forgets the wraps [wrapIds] (their deletion was accepted).
  Future<void> removeSentWraps(String roomId, Set<String> wrapIds);

  /// 26/11/2026: [reactor]'s reaction to [messageId] of [roomId] (empty
  /// [emoji] takes it back). False when the message is not in that room.
  Future<bool> setReaction(String roomId, String messageId, String reactor, String emoji);

  /// Every listed room was read from the relays up to [unixSeconds].
  Future<void> setSynced(List<String> roomIds, int unixSeconds);

  /// Gift-wrap or event ids already handled.
  Future<bool> isEventProcessed(String eventId);
  Future<void> markEventProcessed(String eventId);

  /// True when the user blocked [pubkey] in the private chats: their group
  /// messages are dropped too.
  Future<bool> isBlocked(String pubkey);

  /// Saves an incoming message (or system line) and updates the room
  /// summary. Returns false (and changes nothing) for a known message id or
  /// an unknown room.
  Future<bool> saveIncoming(RoomIncomingRecord record, {required bool countAsUnread});

  /// Saves a new outgoing message ([MessageStatus.pending]) and updates the
  /// summary (hidden messages do not). Nothing happens for a known id.
  Future<void> saveOutgoing(RoomOutgoingRecord record);
  Future<RoomOutgoingRecord?> getOutgoing(String messageId);

  /// Outgoing messages still pending (sent again on reconnect).
  Future<List<RoomOutgoingRecord>> pendingOutgoing();

  /// pending -> sent / failed, failed -> pending (retry). Never backwards
  /// from sent.
  Future<void> updateOutgoingStatus(String messageId, MessageStatus status);
}

/// A member as stored with a group.
class RoomMemberRecord {
  const RoomMemberRecord({
    required this.pubkey,
    required this.active,
    required this.changedAt,
    this.nickname,
  });

  final String pubkey;

  /// False once the member left.
  final bool active;

  /// Unix seconds of the last join, add, leave or message seen.
  final int changedAt;

  /// Nickname their Haha app sent in a group message, if any.
  final String? nickname;
}

/// A previous group key, still read until [until] (unix seconds) for the
/// messages members wrote before they got the new key.
class OldGroupKey {
  const OldGroupKey({required this.secretHex, required this.until});

  final String secretHex;
  final int until;

  Map<String, Object> toJson() => <String, Object>{'k': secretHex, 'u': until};

  static OldGroupKey? fromJson(Object? json) {
    if (json is! Map) return null;
    final k = json['k'];
    final u = json['u'];
    if (k is! String || u is! int) return null;
    return OldGroupKey(secretHex: k, until: u);
  }
}

/// Owner side: someone who joined with the key and asked to be admitted.
class JoinRequestRecord {
  const JoinRequestRecord({required this.pubkey, required this.at, this.nickname, this.viaKey});

  final String pubkey;

  /// Unix seconds of the request.
  final int at;
  final String? nickname;

  /// Public key of the group key the request was written to (the key the
  /// person holds).
  final String? viaKey;
}

/// A group or channel as the engine sees it.
class RoomRecord {
  const RoomRecord({
    required this.roomId,
    required this.kind,
    required this.name,
    required this.joinedAt,
    this.about,
    this.secretHex,
    this.ownerPubkey,
    this.lastSyncAt = 0,
    this.infoAt = 0,
    this.members = const <RoomMemberRecord>[],
    this.keyEpoch = 0,
    this.keySetAt = 0,
    this.oldKeys = const <OldGroupKey>[],
    this.joinState = RoomJoinState.member,
    this.joinRequests = const <JoinRequestRecord>[],
  });

  /// Group id (public key of the first group key) or channel key (64
  /// lowercase hex).
  final String roomId;
  final RoomKind kind;
  final String name;
  final String? about;

  /// Group secret, or channel secret when this phone owns the channel. Null
  /// for a followed channel.
  final String? secretHex;

  /// Creator of the group (when known) or nothing for a channel.
  final String? ownerPubkey;

  /// When this phone created, joined or followed it.
  final DateTime joinedAt;

  /// Unix seconds; 0 = never synced.
  final int lastSyncAt;

  /// Unix seconds of the group info / channel metadata applied.
  final int infoAt;
  final List<RoomMemberRecord> members;

  /// Group: 0 for the first key, +1 at every key change.
  final int keyEpoch;

  /// 28/11/2026: when the current key was made (0: unknown, older group).
  final int keySetAt;

  /// Group: previous keys still read for a while.
  final List<OldGroupKey> oldKeys;
  final RoomJoinState joinState;

  /// Group, owner only: requests waiting for approval.
  final List<JoinRequestRecord> joinRequests;

  bool get isOwnedChannel => kind == RoomKind.channel && secretHex != null;

  /// Active member keys.
  Set<String> get activeMembers => <String>{
    for (final m in members)
      if (m.active) m.pubkey,
  };
}

/// How an outgoing room message travels.
enum RoomTransport {
  /// [RoomOutgoingRecord.payloadJson] is a rumor gift-wrapped to the group.
  group,

  /// A signed public event (channel post or metadata), published as is.
  channel,

  /// A rumor gift-wrapped to [RoomOutgoingRecord.directPeer] (an invite).
  direct,
}

class RoomIncomingRecord {
  const RoomIncomingRecord({
    required this.messageId,
    required this.roomId,
    required this.senderPubkey,
    required this.text,
    required this.createdAt,
    this.type = RoomMessageType.text,
    this.senderNickname,
    this.replyTo,
  });

  final String messageId;
  final String roomId;
  final String senderPubkey;
  final String text;
  final DateTime createdAt;
  final RoomMessageType type;
  final String? senderNickname;

  /// 26/11/2026: the message this one answers.
  final String? replyTo;
}

class RoomOutgoingRecord {
  const RoomOutgoingRecord({
    required this.messageId,
    required this.roomId,
    required this.text,
    required this.createdAt,
    required this.payloadJson,
    required this.transport,
    this.type = RoomMessageType.text,
    this.directPeer,
    this.status = MessageStatus.pending,
    this.wrapToKey,
    this.replyTo,
  });

  final String messageId;
  final String roomId;

  /// What the bubble or system line shows.
  final String text;
  final DateTime createdAt;

  /// Rumor JSON (group, direct) or signed event JSON (channel).
  final String payloadJson;
  final RoomTransport transport;
  final RoomMessageType type;

  /// Recipient of a [RoomTransport.direct] message.
  final String? directPeer;
  final MessageStatus status;

  /// [RoomTransport.group]: the group key (public) to wrap to. Null: the
  /// group's current key when it is sent.
  final String? wrapToKey;

  /// 26/11/2026: the message this one answers.
  final String? replyTo;
}
