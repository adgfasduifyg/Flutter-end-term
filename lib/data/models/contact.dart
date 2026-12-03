import 'package:isar_community/isar.dart';

import '../../domain/friend_models.dart';
import '../../domain/message_status.dart';

part 'contact.g.dart';

/// A person the user chats with. One contact = one private chat (NIP-17).
/// Also holds the chat-list summary so the list needs one query.
@collection
class Contact {
  Id id = Isar.autoIncrement;

  /// Blind index of the public key (column "pubkey").
  @Name('pubkey')
  @Index(unique: true)
  late String pubkeyIndex;

  /// 28/11/2026: the fields below marked "sealed" are kept in
  /// [sealedCipher] (AES-GCM JSON under the at-rest key, see
  /// `sealed_rows.dart`); lookup columns hold a keyed hash (blind index), so
  /// a copy of the database file alone shows no key, id or name.
  List<byte>? sealedCipher;

  /// Sealed: 64-char lowercase hex public key.
  @ignore
  late String pubkey;

  /// Sealed: name the user typed for this contact.
  @ignore
  String? localName;

  /// Sealed: nickname the peer's Haha app sent inside an encrypted message.
  @ignore
  String? peerNickname;

  /// Sealed: id of the newest message, so status updates can refresh the
  /// preview tick.
  @ignore
  String? lastMessageId;

  /// Sealed: the peer's NIP-17 inbox relays (kind 10050).
  @ignore
  List<String> inboxRelays = <String>[];

  /// Columns written in clear before 28/11/2026: read once by the
  /// migration (`sealLegacyRows`), empty afterwards.
  @Name('localName')
  String? legacyLocalName;
  @Name('peerNickname')
  String? legacyPeerNickname;
  @Name('lastMessageId')
  String? legacyLastMessageId;
  @Name('inboxRelays')
  List<String> legacyInboxRelays = <String>[];

  bool isFavorite = false;
  bool isBlocked = false;
  bool isVerified = false;

  late DateTime createdAt;

  /// Time of the newest message, used to sort the chat list.
  @Index()
  DateTime? lastMessageAt;

  /// Newest message text, encrypted with the at-rest key (AES-GCM).
  List<byte>? lastPreviewCipher;
  bool lastFromMe = false;

  /// Status of the newest message (meaningless while [lastMessageAt] is null).
  @Enumerated(EnumType.ordinal)
  MessageStatus lastStatus = MessageStatus.received;

  int unreadCount = 0;

  /// When [inboxRelays] were fetched.
  DateTime? inboxRelaysFetchedAt;

  /// Module 6: friendship with this person (only friends send each other
  /// files). Contacts saved before module 6 read [FriendState.none].
  @Enumerated(EnumType.ordinal)
  FriendState friendState = FriendState.none;

  /// Module 6: unix seconds of the newest friend message handled from this
  /// person (their clock), see `FriendRecord.peerSignalAt`.
  int friendSignalAt = 0;
}
