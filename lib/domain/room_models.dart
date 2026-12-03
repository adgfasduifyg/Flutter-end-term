import 'chat_models.dart';
import 'message_status.dart';

/// Module 4: private group or public channel. Stored in Isar by index, so
/// only append new values at the end.
enum RoomKind { group, channel }

/// Module 4: where this phone stands in a group (26/11/2026). Stored in
/// Isar by index: append only.
enum RoomJoinState {
  /// A member: reads and writes.
  member,

  /// Joined with the group key and asked the owner; nothing is shown or
  /// sent until the owner admits this phone.
  pending,

  /// The owner refused the request.
  declined,

  /// The owner removed this phone from the group.
  removed,

  /// 28/11/2026: the owner deleted the group: it stays on the phone, read
  /// only, with its messages.
  dissolved,
}

/// What a room message is. Stored by index: append only.
enum RoomMessageType {
  /// A bubble: group message or channel post.
  text,

  /// A centered line ("Claire Martin đã tham gia nhóm").
  system,

  /// Never shown: a group invite waiting to be sent to a new member.
  hidden,
}

/// One bubble or line in a group or channel. Plain text, already decrypted.
class RoomMessage {
  const RoomMessage({
    required this.messageId,
    required this.roomId,
    required this.senderPubkey,
    required this.senderName,
    required this.fromMe,
    required this.text,
    required this.createdAt,
    required this.status,
    this.type = RoomMessageType.text,
    this.replyTo,
    this.reply,
    this.reactions = const <MessageReactions>[],
  });

  final String messageId;
  final String roomId;

  /// Member who wrote it; the channel key for a channel post.
  final String senderPubkey;

  /// Contact name, else the member's nickname, else "anonNNNN"; the channel
  /// name for a channel post.
  final String senderName;
  final bool fromMe;
  final String text;
  final DateTime createdAt;

  /// Own messages: pending, sent (one tick) or failed. No second tick in
  /// rooms. Others: received.
  final MessageStatus status;
  final RoomMessageType type;

  /// 26/11/2026: the message this one answers.
  final String? replyTo;
  final ReplyPreview? reply;

  /// Emoji reactions, most used first.
  final List<MessageReactions> reactions;

  bool get isSystem => type == RoomMessageType.system;
}

/// A group member for the member list.
class RoomMember {
  const RoomMember({
    required this.pubkey,
    required this.displayName,
    required this.isMe,
    required this.isOwner,
  });

  final String pubkey;
  final String displayName;
  final bool isMe;
  final bool isOwner;
}

/// A group or channel for its screens (header, key, QR, info sheet).
class RoomDetails {
  const RoomDetails({
    required this.roomId,
    required this.kind,
    required this.name,
    required this.about,
    required this.isOwner,
    required this.shareCode,
    required this.members,
    required this.isFavorite,
    this.joinState = RoomJoinState.member,
    this.joinRequests = const <RoomMember>[],
    this.ownerKnown = true,
    this.keyEpoch = 0,
  });

  final String roomId;
  final RoomKind kind;
  final String name;
  final String? about;

  /// Group: this phone created it. Channel: this phone can post.
  final bool isOwner;

  /// Group: the key `HAHA-…`. Channel: its npub.
  final String shareCode;

  /// Active members, me first (empty for a channel).
  final List<RoomMember> members;
  final bool isFavorite;

  /// Group: member, waiting for the owner, refused or removed.
  final RoomJoinState joinState;

  /// Group, owner only: people who joined with the key and wait for
  /// approval, oldest first.
  final List<RoomMember> joinRequests;

  /// Group: the owner is known. Groups joined with a key before anything
  /// was found on the relays have no owner and keep the old open rules.
  final bool ownerKnown;

  /// Group: 0 for the first key, +1 at every key change.
  final int keyEpoch;

  bool get isGroup => kind == RoomKind.group;

  /// Group: this phone may add and remove members, approve requests and
  /// change the key.
  bool get canManage => isGroup && isOwner && joinState == RoomJoinState.member;

  /// Group: the "Thêm thành viên" row is shown (owner only, or anyone in an
  /// old group without a known owner).
  bool get canAddMembers =>
      isGroup && joinState == RoomJoinState.member && (isOwner || !ownerKnown);

  /// Messages can be read and sent (a member, or any channel).
  bool get isActiveMember => !isGroup || joinState == RoomJoinState.member;
}

/// What the join (13) and follow (27) screens show before joining.
class RoomPreview {
  const RoomPreview({
    required this.roomId,
    required this.kind,
    required this.name,
    this.about,
    this.memberCount,
    this.found = true,
    this.alreadyJoined = false,
    this.ownerPubkey,
    this.memberPubkeys = const <String>[],
    this.infoAt = 0,
  });

  final String roomId;
  final RoomKind kind;

  /// The name read from the relays, or a default when [found] is false.
  final String name;
  final String? about;

  /// Group members known from its last info event (null for a channel).
  final int? memberCount;

  /// False when no relay had the group info / channel metadata (the key is
  /// valid but nothing was posted yet, or the relays are unreachable).
  final bool found;

  /// This phone is already in this group / follows or owns this channel.
  final bool alreadyJoined;

  /// Group: who created it (signed its first info event), if found.
  final String? ownerPubkey;

  /// Group: the active members read from its events.
  final List<String> memberPubkeys;

  /// Unix seconds of the info / metadata the name comes from (0 if none).
  final int infoAt;
}
