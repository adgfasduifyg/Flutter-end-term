import 'chat_models.dart';
import 'room_models.dart';

/// Module 4: private groups and public channels, as the screens use them
/// (through `AppScope.of(context).rooms`).
///
/// Group: only people holding the group key read and write; the key is
/// shared as `HAHA-…`, as a QR code, or sent to a member added by hand.
/// Channel: only the owner posts; posts are public and anyone with the
/// channel code (npub) can follow it.
abstract class RoomService {
  /// Every group and channel as chat-list rows. Emits on change.
  Stream<List<ChatSummary>> watchRooms();

  /// Null when the room does not exist (left or deleted). Emits on change.
  Stream<RoomDetails?> watchRoom(String roomId);

  /// Messages, posts and system lines, oldest first. Emits on change.
  Stream<List<RoomMessage>> watchMessages(String roomId);

  /// True when [id] is a group or channel on this phone (a tapped
  /// notification may be for one). Synchronous so the tapped chat opens
  /// without waiting.
  bool isRoom(String id);

  /// Creates a group (this phone is the owner) and invites [members].
  /// Returns its id.
  Future<String> createGroup({required String name, List<String> members});

  /// Invites [members] to a group. Returns how many were added.
  Future<int> addMembers(String roomId, List<String> members);

  /// The group secret in what the user typed or scanned (`HAHA-…` or a
  /// `haha://group/…` link), or null when it is not a valid group key.
  String? parseGroupKey(String input);

  /// Name, description and members of a group, read from the relays.
  Future<RoomPreview> previewGroup(String secretHex);
  Future<String> joinGroup(String secretHex, RoomPreview preview);

  /// Tells the group and deletes it from this phone.
  Future<void> leaveGroup(String roomId);

  /// Group owner (26/11/2026): admits [pubkey], who joined with the key and
  /// asked. The group gets a new key; the new member does not see older
  /// messages.
  Future<void> approveJoin(String roomId, String pubkey);

  /// Group owner: refuses the request of [pubkey].
  Future<void> declineJoin(String roomId, String pubkey);

  /// Group owner: removes [pubkey]; the group gets a new key sent to the
  /// remaining members only.
  Future<void> removeMember(String roomId, String pubkey);

  /// Group owner: gives the group a new key now (same members).
  Future<void> rotateGroupKey(String roomId);

  /// Group owner (28/11/2026): deletes the group for everyone. It stays on
  /// every phone, read only, with its messages; the relays are asked to
  /// delete its wraps.
  Future<void> dissolveGroup(String roomId);

  /// Creates a channel owned by this phone. Returns its id.
  Future<String> createChannel({required String name, String? about});

  /// The channel key (hex) in a channel code (npub, `haha://channel/…`), or
  /// null.
  String? parseChannelCode(String input);
  Future<RoomPreview> previewChannel(String channelPubkey);
  Future<String> followChannel(RoomPreview preview);

  /// Unfollows a channel, or deletes an own channel from this phone.
  Future<void> removeChannel(String roomId);

  /// Sends a group message or (owner only) a channel post. Returns its id.
  /// [replyTo] (26/11/2026): the message it answers (groups).
  Future<String> sendText(String roomId, String text, {String? replyTo});

  /// 26/11/2026: our emoji reaction to a group message; empty takes it back.
  Future<void> sendReaction(String roomId, String messageId, String emoji);
  Future<void> retry(String messageId);

  Future<void> markRead(String roomId);
  Future<void> setFavorite(String roomId, bool value);

  /// What the QR code of a group key (12) or channel (25) holds.
  String shareLink(RoomDetails room);

  /// The room on screen: no notification, no unread count for it.
  set openRoom(String? roomId);
}
