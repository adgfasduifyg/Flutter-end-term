import 'package:isar_community/isar.dart';

import '../../domain/message_status.dart';
import '../../domain/room_models.dart';

part 'room_message.g.dart';

/// Module 4: a group message, channel post or system line saved on the
/// phone. Text and payload are encrypted with the at-rest key, like
/// [StoredMessage].
@collection
class RoomMessageRow {
  Id id = Isar.autoIncrement;

  /// Rumor id (group), event id (channel) or a local id (system line).
  /// Blind index of the message id (column "messageId").
  @Name('messageId')
  @Index(unique: true)
  late String messageIndex;

  /// Blind index of the room id (column "roomId").
  @Name('roomId')
  @Index(composite: [CompositeIndex('createdAt')])
  late String roomIndex;

  /// 28/11/2026: the fields below marked "sealed" are kept in
  /// [sealedCipher] (AES-GCM JSON under the at-rest key, see
  /// `sealed_rows.dart`); lookup columns hold a keyed hash (blind index), so
  /// a copy of the database file alone shows no key, id or name.
  List<byte>? sealedCipher;

  /// Sealed: the message id.
  @ignore
  late String messageId;

  /// Sealed: the room id.
  @ignore
  late String roomId;

  /// Sealed: member who wrote it; the channel key for a post.
  @ignore
  late String senderPubkey;

  /// Sealed, outgoing invite: its recipient.
  @ignore
  String? directPeer;

  /// Sealed, group transport: the group key to wrap to (null: current).
  @ignore
  String? wrapToKey;

  /// Sealed: id of the message this one answers (26/11/2026).
  @ignore
  String? replyTo;

  /// Written in clear before 28/11/2026 (read once by the migration).
  @Name('senderPubkey')
  String? legacySenderPubkey;
  @Name('directPeer')
  String? legacyDirectPeer;
  @Name('wrapToKey')
  String? legacyWrapToKey;
  @Name('replyTo')
  String? legacyReplyTo;

  late bool fromMe;

  @Enumerated(EnumType.ordinal)
  RoomMessageType type = RoomMessageType.text;

  /// Encrypted text (a system line holds its JSON description).
  late List<byte> contentCipher;

  late DateTime createdAt;
  late DateTime storedAt;

  @Index()
  @Enumerated(EnumType.ordinal)
  late MessageStatus status;

  /// Outgoing only: encrypted rumor / signed event JSON, re-sent as is.
  List<byte>? payloadCipher;

  /// Outgoing only: how it travels (RoomTransport index).
  int transport = 0;

  /// Reactions as JSON {reactor pubkey: emoji}, encrypted at rest.
  List<byte>? reactionsCipher;
}
