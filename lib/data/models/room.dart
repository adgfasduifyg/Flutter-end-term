import 'package:isar_community/isar.dart';

import '../../domain/message_status.dart';
import '../../domain/room_models.dart';

part 'room.g.dart';

/// Module 4: a private group or a public channel on this phone. Also holds
/// the chat-list summary, like [Contact] does for a private chat.
@collection
class Room {
  Id id = Isar.autoIncrement;

  /// Blind index of the room id (column "roomId").
  @Name('roomId')
  @Index(unique: true)
  late String roomIndex;

  /// 28/11/2026: the fields below marked "sealed" are kept in
  /// [sealedCipher] (AES-GCM JSON under the at-rest key, see
  /// `sealed_rows.dart`); lookup columns hold a keyed hash (blind index), so
  /// a copy of the database file alone shows no key, id or name.
  List<byte>? sealedCipher;

  /// Sealed: public key of the group or channel (64 lowercase hex).
  @ignore
  late String roomId;

  @Enumerated(EnumType.ordinal)
  late RoomKind kind;

  /// Sealed: name and description.
  @ignore
  late String name;
  @ignore
  String? about;

  /// Sealed: creator of the group, when known.
  @ignore
  String? ownerPubkey;

  /// Sealed: the members.
  @ignore
  List<RoomMemberEntry> members = <RoomMemberEntry>[];

  /// Sealed: who wrote the newest message, and its id.
  @ignore
  String? lastSenderPubkey;
  @ignore
  String? lastMessageId;

  /// Sealed, group, owner only: requests waiting for approval.
  @ignore
  List<JoinRequestEntry> joinRequests = <JoinRequestEntry>[];

  /// Columns written in clear before 28/11/2026: read once by the
  /// migration (`sealLegacyRows`), empty afterwards.
  @Name('name')
  String? legacyName;
  @Name('about')
  String? legacyAbout;
  @Name('ownerPubkey')
  String? legacyOwnerPubkey;
  @Name('members')
  List<RoomMemberEntry> legacyMembers = <RoomMemberEntry>[];
  @Name('lastSenderPubkey')
  String? legacyLastSenderPubkey;
  @Name('lastMessageId')
  String? legacyLastMessageId;
  @Name('joinRequests')
  List<JoinRequestEntry> legacyJoinRequests = <JoinRequestEntry>[];

  /// Group secret, or the channel secret of an own channel, encrypted with
  /// the at-rest key (AES-GCM). Null for a followed channel.
  List<byte>? secretCipher;

  late DateTime joinedAt;

  /// Unix seconds of the last sync with the relays (0 = never).
  int lastSyncAt = 0;

  /// Unix seconds of the group info / channel metadata applied.
  int infoAt = 0;

  bool isFavorite = false;

  /// Time of the newest shown message, used to sort the chat list.
  @Index()
  DateTime? lastMessageAt;

  /// Newest message text (or system line JSON), encrypted (AES-GCM). The
  /// sender name is added when shown, with the current names.
  List<byte>? lastPreviewCipher;
  bool lastFromMe = false;

  /// What the newest message is.
  @Enumerated(EnumType.ordinal)
  RoomMessageType lastType = RoomMessageType.text;

  @Enumerated(EnumType.ordinal)
  MessageStatus lastStatus = MessageStatus.received;

  int unreadCount = 0;

  /// Group (26/11/2026): 0 for the first key, +1 at every key change.
  int keyEpoch = 0;

  /// Group: previous keys still read (JSON list of `OldGroupKey`),
  /// encrypted at rest like the secret.
  List<byte>? oldKeysCipher;

  /// 28/11/2026: when the current group key was made (unix seconds; 0 for
  /// groups made before). The owner changes it every 24 hours.
  int keySetAt = 0;

  /// 28/11/2026: our own group wraps still on the relays (encrypted JSON
  /// list of [wrap id, one-time secret key, expiry]): "delete group" asks
  /// the relays to delete them, signed by those keys.
  List<byte>? sentWrapsCipher;

  /// Group: member, waiting for the owner, refused or removed.
  @Enumerated(EnumType.ordinal)
  RoomJoinState joinState = RoomJoinState.member;
}

/// Owner side: someone who asked to join with the key.
@embedded
class JoinRequestEntry {
  String pubkey = '';
  int at = 0;
  String? nickname;
  String? viaKey;
}

/// A member of a group (sealed with the room since 28/11/2026).
@embedded
class RoomMemberEntry {
  String pubkey = '';
  bool active = true;

  /// Unix seconds of the last join, add, leave or message seen.
  int changedAt = 0;

  /// Nickname their Haha app sent in the group.
  String? nickname;
}
