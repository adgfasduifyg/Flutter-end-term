import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../domain/chat_models.dart';
import '../domain/message_status.dart';
import '../domain/room_models.dart';
import '../messaging/messaging_engine.dart';
import '../nostr/crypto/hex.dart';
import '../nostr/keys.dart';
import '../nostr/kinds.dart';
import '../nostr/nip19.dart';
import '../nostr/nip59.dart';
import '../nostr/nostr_event.dart';
import '../nostr/relay/relay_connection.dart';
import '../nostr/relay/relay_pool.dart';
import 'room_protocol.dart';
import 'room_store.dart';
import '../l10n/l10n.dart';

part 'room_engine_groups.dart';
part 'room_engine_channels.dart';
part 'room_engine_sending.dart';
part 'room_engine_receiving.dart';

/// Sends a private rumor to a peer (NIP-17 gift wrap), as
/// [MessagingEngine.sendRumor] does. True when a relay accepted it.
typedef DirectRumorSender = Future<bool> Function(String peerPubkey, NostrEvent rumor);

/// A new group message, channel post or system line, emitted by
/// [RoomEngine.incoming] after it was saved.
class RoomIncoming {
  const RoomIncoming({
    required this.roomId,
    required this.kind,
    required this.messageId,
    required this.senderPubkey,
    required this.text,
    required this.type,
    required this.countedAsUnread,
    this.senderNickname,
  });

  final String roomId;
  final RoomKind kind;
  final String messageId;
  final String senderPubkey;

  /// Message text, or the system line JSON ([SystemLine]).
  final String text;
  final RoomMessageType type;
  final bool countedAsUnread;
  final String? senderNickname;
}

/// What happened in a system line, stored as JSON in the message text and
/// turned into Vietnamese when shown (with the names known at that time).
class SystemLine {
  const SystemLine(this.event, {this.actor, this.members = const <String>[]});

  /// created, joined (by key, old open groups), invited (I was added),
  /// join, leave, add, channelCreated, followed; since 26/11/2026 also
  /// requested (I asked to join), request (owner: someone asks), approved
  /// (I was admitted), declined, removedMe, remove, rekey.
  final String event;
  final String? actor;
  final List<String> members;

  String toJson() => jsonEncode(<String, Object?>{
    'e': event,
    if (actor != null) 'a': actor,
    if (members.isNotEmpty) 'm': members,
  });

  static SystemLine? parse(String text) {
    try {
      final json = jsonDecode(text);
      if (json is! Map<String, dynamic>) return null;
      final event = json['e'];
      if (event is! String) return null;
      final members = json['m'];
      return SystemLine(
        event,
        actor: json['a'] is String ? json['a'] as String : null,
        members: members is List ? members.whereType<String>().toList() : const <String>[],
      );
    } catch (_) {
      return null;
    }
  }
}

/// Module 4: private groups and public channels over the relay pool of the
/// [MessagingEngine] (pure Dart, no Flutter). See `room_protocol.dart` for
/// the event formats.
///
/// Sending works like private messages: saved as pending first, one relay
/// OK = sent (one tick, no second tick in rooms), no OK within
/// [sendTimeout] = failed (tap to retry). Group events and invites are not
/// shown with ticks: they stay pending until a relay accepts them and are
/// sent again on every reconnect.
///
/// Receiving: one subscription for the gift wraps of every group (`#p` =
/// the group keys) and one for the posts and metadata of every followed
/// channel (`authors` = the channel keys), both from the last sync.
class RoomEngine implements RelayPoolClient {
  RoomEngine({
    required this._store,
    required this._keys,
    required this._sendDirect,
    this._nickname,
    this._sendTimeout = const Duration(seconds: 30),
    this._clock = DateTime.now,
  });

  /// 28/11/2026: the owner gives each group a new key this often, on top
  /// of every change of members.
  static const Duration groupKeyLifetime = Duration(hours: 24);

  /// How often the owner's phone checks for group keys to change.
  static const Duration keyCheckInterval = Duration(minutes: 15);

  /// Group wraps carry timestamps up to 24 hours in the past
  /// ([GiftWrap.maxTimestampShiftSeconds]), plus 10 minutes of clock drift.
  static const int groupLookbackSeconds = GiftWrap.maxTimestampShiftSeconds + 10 * 60;

  /// Channel posts carry their real time; 10 minutes covers clock drift.
  static const int channelLookbackSeconds = 10 * 60;

  /// Receive window of groups and channels: like private chats
  /// (`MessagingEngine.receiveWindow`, 72 h). Group wraps and channel posts
  /// expire on the relays after 72 h (NIP-40), so nothing older is asked
  /// for, and an older event a relay still sends is dropped.
  static const Duration receiveWindow = MessagingEngine.receiveWindow;

  /// A previous group key is still read this long after the group got a new
  /// one (the receive window plus clock drift): members who had not yet
  /// received the new key wrote with the old one.
  static const Duration oldKeyGrace = Duration(hours: 72, minutes: 10);

  /// The owner sends the group info again when the last one is older than
  /// this (group wraps expire after 72 h).
  static const Duration infoRefreshAge = Duration(hours: 48);

  /// A message written up to this long before this phone was admitted
  /// still shows (clocks differ a little).
  static const Duration joinSlack = Duration(seconds: 60);

  /// Wraps read to preview a group before joining (each costs a few ms).
  static const int previewWrapLimit = 200;

  /// Longest wait for the relays when previewing.
  static const Duration previewTimeout = Duration(seconds: 6);

  /// Longest text of a group message or channel post.
  static const int maxTextLength = 4000;

  /// Messages dated further in the future are shown at the receive time.
  static const Duration maxClockSkew = Duration(minutes: 10);

  final RoomStore _store;
  final NostrKeyPair _keys;
  final DirectRumorSender _sendDirect;
  final String? Function()? _nickname;
  final Duration _sendTimeout;
  final DateTime Function() _clock;

  final StreamController<RoomIncoming> _incomingController =
      StreamController<RoomIncoming>.broadcast();
  final StreamController<void> _roomsChanged = StreamController<void>.broadcast();

  RelayPool? _pool;
  bool _connected = false;
  bool _disposed = false;

  /// Incremented on every pool start and stop: older background work stops.
  int _generation = 0;
  Set<String> _inFlight = <String>{};
  String? _groupSubId;
  String? _channelSubId;
  Timer? _keyTimer;

  /// Every group key read now (current and recent old ones), by its public
  /// key, to open wraps.
  final Map<String, _GroupKey> _groupKeys = <String, _GroupKey>{};

  /// The current key of every group, by group id.
  final Map<String, NostrKeyPair> _currentKeys = <String, NostrKeyPair>{};

  /// Followed channels (ids), to check post authors.
  Set<String> _followed = <String>{};

  /// Incoming events are handled one at a time, in arrival order.
  Future<void> _queue = Future<void>.value();

  /// Subscription changes run one after the other.
  Future<void> _subscribing = Future<void>.value();

  String? _openRoom;

  /// The room on screen: its messages are not counted as unread.
  String? get openRoom => _openRoom;
  set openRoom(String? roomId) => _openRoom = roomId?.trim().toLowerCase();

  /// New incoming messages, posts and system lines, after they were saved.
  Stream<RoomIncoming> get incoming => _incomingController.stream;

  /// A room was created, joined, followed, left or deleted by this engine.
  Stream<void> get roomsChanged => _roomsChanged.stream;

  String get publicKeyHex => _keys.publicKeyHex;

  bool get isOnline => _pool != null && _connected;

  // --- pool lifecycle (RelayPoolClient) ---

  @override
  void poolStarted(RelayPool pool) {
    if (_disposed) return;
    _pool = pool;
    _connected = pool.currentStatus == ConnectionStatus.connected;
    final generation = ++_generation;
    _inFlight = <String>{};
    _groupSubId = null;
    _channelSubId = null;
    unawaited(_resubscribe());
    unawaited(_resendPending(generation));
    unawaited(_refreshGroupInfo(generation));
    unawaited(_rotateDueKeys(generation));
    unawaited(_deleteDissolvedWraps(generation));
    _keyTimer?.cancel();
    _keyTimer = Timer.periodic(RoomEngine.keyCheckInterval, (_) {
      if (_isCurrent(generation)) unawaited(_rotateDueKeys(generation));
    });
  }

  @override
  void poolConnected() {
    _connected = true;
    if (_pool != null) {
      unawaited(_resendPending(_generation));
      unawaited(_deleteDissolvedWraps(_generation));
    }
  }

  @override
  void poolStopped() {
    _keyTimer?.cancel();
    _keyTimer = null;
    _generation++;
    _pool = null;
    _connected = false;
    _groupSubId = null;
    _channelSubId = null;
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    poolStopped();
    // 28/11/2026: let room events already being saved finish (see
    // MessagingEngine.stop).
    await _queue.timeout(const Duration(seconds: 5), onTimeout: () {});
    await _incomingController.close();
    await _roomsChanged.close();
  }

  bool _isCurrent(int generation) => !_disposed && _pool != null && generation == _generation;

  // --- public API; the work is done in the part files ---

  /// Creates a group owned by this phone (`room_engine_groups.dart`).
  Future<String> createGroup({
    required String name,
    String? about,
    List<String> members = const <String>[],
  }) => _createGroup(name: name, about: about, members: members);

  /// Invites [members] to the group. Returns the number of people invited.
  Future<int> addMembers(String roomId, List<String> members) => _addMembers(roomId, members);

  /// What the relays know about the group with [secretHex].
  Future<RoomPreview> previewGroup(String secretHex) => _previewGroup(secretHex);

  /// Joins the group with [secretHex].
  Future<String> joinGroup(String secretHex, RoomPreview preview) => _joinGroup(secretHex, preview);

  /// Leaves the group and deletes it from this phone.
  Future<void> leaveGroup(String roomId) => _leaveGroup(roomId);

  /// Owner: admits [pubkey], who asked to join with the key.
  Future<void> approveJoin(String roomId, String pubkey) => _approveJoin(roomId, pubkey);

  /// Owner: refuses the request of [pubkey].
  Future<void> declineJoin(String roomId, String pubkey) => _declineJoin(roomId, pubkey);

  /// Owner: removes [pubkey]; the group gets a new key.
  Future<void> removeMember(String roomId, String pubkey) => _removeMember(roomId, pubkey);

  /// Owner: gives the group a new key now.
  Future<void> rotateGroupKey(String roomId) => _rotateGroupKey(roomId);

  /// 28/11/2026: owner: gives every owned group whose key is older than
  /// [groupKeyLifetime] a new one (also run every [keyCheckInterval] while
  /// online). Returns the number of groups that got a new key.
  Future<int> rotateDueGroupKeys() => _rotateDueKeys(_generation);

  /// 28/11/2026: owner: deletes the group for everyone. The members are
  /// told, every phone asks the relays to delete its own wraps of the group,
  /// and the group stays on each phone, read only, with its messages.
  Future<void> dissolveGroup(String roomId) => _dissolveGroup(roomId);

  /// Rumor handler for group invites (kind 1820).
  Future<void> handleInvite(NostrEvent rumor, String sender) => _handleInvite(rumor, sender);

  /// Creates a channel owned by this phone (`room_engine_channels.dart`).
  Future<String> createChannel({required String name, String? about}) =>
      _createChannel(name: name, about: about);

  /// Name and description of a channel from the relays.
  Future<RoomPreview> previewChannel(String channelPubkey) => _previewChannel(channelPubkey);

  /// Follows the channel of [preview].
  Future<String> followChannel(RoomPreview preview) => _followChannel(preview);

  /// Stops following (or deletes an own channel from this phone).
  Future<void> removeChannel(String roomId) => _removeChannel(roomId);

  /// Sends [text] to a group or own channel (`room_engine_sending.dart`).
  Future<String> sendText(String roomId, String text, {String? replyTo}) =>
      _sendText(roomId, text, replyTo: replyTo);

  /// 26/11/2026: our emoji reaction to a group message (empty takes it back).
  Future<void> sendReaction(String roomId, String messageId, String emoji) =>
      _sendReaction(roomId, messageId, emoji);

  /// Sends a failed message again.
  Future<void> retry(String messageId) => _retry(messageId);

  // --- helpers ---

  Future<RoomRecord> _requireGroup(String roomId) async {
    final room = await _store.room(roomId);
    if (room == null || room.kind != RoomKind.group || room.secretHex == null) {
      throw StateError(l10n.groupNotFound);
    }
    return room;
  }

  Future<void> _deleteRoom(String roomId) async {
    await _store.deleteRoom(roomId);
    _groupKeys.removeWhere((_, k) => k.roomId == roomId);
    _currentKeys.remove(roomId);
    _followed.remove(roomId);
    _afterRoomsChanged();
  }

  /// Valid, distinct keys other than ours.
  List<String> _cleanMembers(List<String> members) {
    final out = <String>[];
    for (final raw in members) {
      final key = raw.trim().toLowerCase();
      if (key == _keys.publicKeyHex || out.contains(key)) continue;
      if (!isValidPublicKeyHex(key)) throw ArgumentError(l10n.invalidPublicKey);
      out.add(key);
    }
    if (out.length >= maxGroupMembers) {
      throw ArgumentError(l10n.aGroupHasAtMostMembers(maxGroupMembers));
    }
    return out;
  }

  DateTime _clampedTime(int seconds) {
    final now = _nowSeconds();
    var at = seconds;
    if (at > now + maxClockSkew.inSeconds) at = now;
    if (at < 0) at = 0;
    return _fromSeconds(at);
  }

  int _nowSeconds() => _clock().millisecondsSinceEpoch ~/ 1000;
}

/// A group key and the group it opens.
class _GroupKey {
  const _GroupKey(this.roomId, this.keys);

  final String roomId;
  final NostrKeyPair keys;
}

DateTime _fromSeconds(int seconds) => DateTime.fromMillisecondsSinceEpoch(seconds * 1000);

RelayFilters _groupFilters(List<String> ids, int since) => <Map<String, dynamic>>[
  <String, dynamic>{
    'kinds': <int>[NostrKinds.giftWrap],
    '#p': ids,
    'since': max(0, since),
  },
];

RelayFilters _channelFilters(List<String> ids, int since) => <Map<String, dynamic>>[
  <String, dynamic>{
    'kinds': <int>[RoomKinds.channelPost],
    'authors': ids,
    'since': max(0, since),
  },
  <String, dynamic>{
    'kinds': <int>[RoomKinds.channelMetadata],
    'authors': ids,
  },
];
