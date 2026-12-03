import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../domain/chat_models.dart';
import '../domain/chat_notice.dart';
import '../domain/file_models.dart';
import '../domain/message_status.dart';
import '../nostr/crypto/hex.dart';
import '../nostr/crypto/ratchet.dart';
import '../nostr/keys.dart';
import '../nostr/kinds.dart';
import '../nostr/nip59.dart';
import '../nostr/nostr_event.dart';
import '../nostr/relay/relay_connection.dart';
import '../nostr/relay/relay_pool.dart';
import 'file_message_codec.dart';
import 'message_store.dart';
import 'relay_defaults.dart';
import '../l10n/l10n.dart';

part 'messaging_engine_sending.dart';
part 'messaging_engine_friends.dart';
part 'messaging_engine_relay_lists.dart';
part 'messaging_engine_receiving.dart';
part 'messaging_engine_sessions.dart';

/// A new private message, emitted by [MessagingEngine.incoming] after it was
/// saved.
class IncomingMessage {
  const IncomingMessage({
    required this.peerPubkey,
    required this.messageId,
    required this.text,
    required this.createdAt,
    required this.countedAsUnread,
    this.peerNickname,
    this.attachment,
    this.notice = ChatNotice.none,
  });

  /// Sender (the key that signed the seal).
  final String peerPubkey;

  /// Rumor id (kind 14, or 15 for a file).
  final String messageId;

  /// The text; for a file message the download link.
  final String text;

  /// Module 2: the file of a kind-15 message (null for text).
  final FileAttachment? attachment;

  /// Send time chosen by the sender.
  final DateTime createdAt;

  /// Nickname from the "haha_name" tag, if any.
  final String? peerNickname;

  /// False when the chat was open on screen when the message arrived.
  final bool countedAsUnread;

  /// Module 3: [ChatNotice.keyConfirmed] when the sender confirmed our key
  /// (kind 1815; [text] is empty then).
  final ChatNotice notice;
}

/// Module 4: something else that uses the engine's relay connections
/// (groups and channels, `lib/rooms/room_engine.dart`), so Haha keeps one
/// connection per relay. Told about every start, reconnect and stop.
abstract class RelayPoolClient {
  /// A new pool was created and started (by [MessagingEngine.start]).
  void poolStarted(RelayPool pool);

  /// The pool went from not connected to connected.
  void poolConnected();

  /// The pool is being closed (by [MessagingEngine.stop]).
  void poolStopped();
}

/// Module 4: handles a private rumor of a kind the engine does not know
/// (group invites). [sender] signed the seal; blocked senders never get here.
typedef RumorHandler = Future<void> Function(NostrEvent rumor, String sender);

/// Module 7: a signaling message for a direct file transfer (rumor kind
/// 1822 in an ephemeral gift wrap), from a sender who is not blocked.
class IncomingSignal {
  const IncomingSignal({
    required this.senderPubkey,
    required this.content,
    required this.createdAt,
  });

  /// The key that signed the seal (the real sender).
  final String senderPubkey;

  /// JSON text, see `lib/p2p/p2p_signal.dart`.
  final String content;

  /// Rumor time, unix seconds (sender's clock).
  final int createdAt;
}

/// NIP-17 private messaging over a [RelayPool] (pure Dart, no Flutter).
///
/// Sending: kind-14 rumor -> seal -> gift wrap, saved as pending first, then
/// published to our relays plus the peer's inbox relays (kind 10050). One
/// relay OK = sent; no OK within [sendTimeout] = failed.
/// Receiving: one inbox subscription for gift wraps addressed to us; each
/// new wrap is unwrapped and saved. 28/11/2026: no read receipt is sent
/// back any more (it told the relay when a message was read).
///
/// Module 2 (files): a file message is a kind-15 rumor whose content is the
/// download link of the encrypted file ([sendFile]). It goes through exactly
/// the same path as a text: pending, 1 tick on a relay OK, failed after
/// [sendTimeout], retry with the same rumor.
///
/// Module 3 (QR codes): a key confirmation ([sendKeyConfirmation], rumor
/// kind 1815) tells the peer we scanned their QR code or confirmed their key.
/// It takes the same path again and is stored as a [ChatNotice] line.
///
/// Module 6 (friends): friend requests, accepts, declines and removals
/// (rumor kinds 1816-1819) take that path too; [FriendState] changes only
/// when both people agreed (see [sendFriendRequest]).
///
/// Module 7 (direct file transfer): [sendSignal] and [signals] carry the
/// WebRTC signaling between two Haha apps in ephemeral gift wraps (kind
/// 21059) that relays never store.
///
/// HaHa-only protocol (19/11/2026, see `GiftWrap` and `HahaCipher`): every
/// wrap is encrypted with HaHa's own cipher, so other Nostr apps cannot read
/// HaHa messages and HaHa ignores theirs. Stored wraps expire 72 h after
/// their `created_at` (NIP-40), the inbox reads only the last
/// [receiveWindow] (72 h), and each private wrap is deleted from the relays
/// by the receiver as soon as its message is saved (NIP-09, signed with the
/// wrap's one-time key that the sender put in the seal).
class MessagingEngine {
  MessagingEngine({
    required this._store,
    required this._keys,
    List<String> relays = RelayDefaults.relays,
    List<String>? inboxRelays,
    this._nickname,
    this._connector,
    this._connectTimeout = const Duration(seconds: 15),
    this._sendTimeout = const Duration(seconds: 30),
    this._clock = DateTime.now,
    this._inboxEoseWait = inboxEoseTimeout,
  }) : _relays = List<String>.unmodifiable(relays),
       _inboxRelays = List<String>.unmodifiable(inboxRelays ?? relays);

  /// Longest wait for a peer's kind 10050 before sending without it.
  static const Duration inboxLookupTimeout = Duration(milliseconds: 3500);

  /// A peer's inbox relay list is looked up again after this.
  static const Duration inboxRelayCacheAge = Duration(hours: 24);

  /// At most this many inbox relays of a peer are used. Module 8: a Haha
  /// user lists up to 10 relays of their own first, then the 5 built-in
  /// relays (which every Haha app already uses).
  static const int maxPeerInboxRelays = 10;

  /// Peer nicknames are cut to this many characters.
  static const int maxNicknameLength = 40;

  /// Messages dated further in the future are shown at the receive time.
  static const Duration maxClockSkew = Duration(minutes: 10);

  /// The inbox asks for wraps from (last sync - 24 hours - 10 minutes): wrap
  /// timestamps are random up to 24 hours in the past
  /// ([GiftWrap.maxTimestampShiftSeconds]), plus 10 minutes of clock drift.
  static const int inboxLookbackSeconds = GiftWrap.maxTimestampShiftSeconds + 10 * 60;

  /// Receive window: a gift wrap whose `created_at` is older than this is
  /// never asked for and is dropped if a relay sends it anyway (bitchat:
  /// 48 h + 15 min; HaHa: 72 h, user request of 19/11/2026). It equals the
  /// wraps' NIP-40 lifetime ([GiftWrap.lifetimeSeconds]), so a wrap stops
  /// being read exactly when relays may delete it. A phone offline for longer
  /// than 48 h can therefore miss messages (wraps live 48-72 h after they
  /// were really sent, because `created_at` is moved back by up to 24 h).
  static const Duration receiveWindow = Duration(seconds: GiftWrap.lifetimeSeconds);


  /// A relay that sends no EOSE for the inbox within this time does not hold
  /// back saving the last sync time.
  static const Duration inboxEoseTimeout = Duration(seconds: 10);

  /// [inboxEoseTimeout] for this engine (tests use a shorter one).
  final Duration _inboxEoseWait;


  final MessageStore _store;
  final NostrKeyPair _keys;
  List<String> _relays;

  /// Relays published in our kind 10050 (module 5: the built-in relays, the
  /// ones every Haha user reads).
  List<String> _inboxRelays;
  final String? Function()? _nickname;
  RelayConnector? _connector;
  Duration _connectTimeout;
  final Duration _sendTimeout;
  final DateTime Function() _clock;

  final StreamController<ConnectionStatus> _statusController =
      StreamController<ConnectionStatus>.broadcast();
  final StreamController<IncomingMessage> _incomingController =
      StreamController<IncomingMessage>.broadcast();
  final StreamController<IncomingSignal> _signalController =
      StreamController<IncomingSignal>.broadcast();
  ConnectionStatus _status = ConnectionStatus.offline;

  /// Module 7: ids of signaling wraps already handled (several relays send
  /// the same wrap), newest last.
  final Set<String> _seenSignals = <String>{};

  /// Module 6: friend messages from people without a chat yet, by sender:
  /// rumor time of the newest one handled (see `FriendRecord.peerSignalAt`).
  final Map<String, int> _friendSignalAt = <String, int>{};

  RelayPool? _pool;
  StreamSubscription<ConnectionStatus>? _poolStatusSub;

  /// 26/11/2026: reactions not accepted by a relay yet, by "peer:message".
  final Map<String, NostrEvent> _pendingReactions = <String, NostrEvent>{};
  bool _running = false;
  bool _disposed = false;

  /// Incremented by every [start] and [stop]; background work started under
  /// an older value stops without touching the store.
  int _generation = 0;

  /// Outgoing message ids being published right now (one set per start).
  Set<String> _inFlight = <String>{};

  /// Running kind-10050 lookups, one per peer.
  final Map<String, Future<List<String>>> _lookups = <String, Future<List<String>>>{};

  /// Generation in which our kind 10050 is being published, if any.
  int? _relayListGeneration;

  /// Module 8: publish our kind 10050 again once the current publish ends.
  bool _relayListAgain = false;

  /// Time of the last kind 10050 we signed.
  int _relayListAt = 0;

  /// Incoming wraps are handled one at a time, in arrival order.
  Future<void> _queue = Future<void>.value();

  String? _openChat;

  /// Module 4: users of the relay pool, and handlers of other rumor kinds.
  final List<RelayPoolClient> _poolClients = <RelayPoolClient>[];
  final Map<int, RumorHandler> _rumorHandlers = <int, RumorHandler>{};

  // --- 28/11/2026: PQXDH + Double Ratchet (messaging_engine_sessions.dart) ---

  /// Our prekeys (loaded at start).
  OwnPrekeys? _prekeys;

  /// Double Ratchet sessions by session id, and the one used to send to
  /// each contact.
  final Map<String, RatchetSession> _sessions = <String, RatchetSession>{};
  final Map<String, String> _activeSession = <String, String>{};

  /// One running session task per contact.
  final Map<String, Future<void>> _peerLocks = <String, Future<void>>{};

  /// Keys wraps may be addressed to: our npub and our daily receive keys.
  Map<String, NostrKeyPair> _addressKeys = <String, NostrKeyPair>{};
  final Map<String, NostrKeyPair> _inboxKeyCache = <String, NostrKeyPair>{};
  int _addressDay = -1;
  String? _inboxSubId;
  String? _signalSubId;
  Timer? _dayTimer;
  final Map<String, Future<PrekeyBundle?>> _bundleLookups = <String, Future<PrekeyBundle?>>{};
  Completer<void> _bundlePublished = Completer<void>();

  /// Completes once our prekey bundle is on a relay (contacts can start a
  /// session with us).
  Future<void> get prekeyBundlePublished => _bundlePublished.future;

  /// Tests only: [rumor] (ours) sealed and wrapped for [peer] exactly as
  /// the engine would send it, at time [now], without publishing it.
  Future<NostrEvent> wrapRumorFor(
    String peer,
    NostrEvent rumor, {
    DateTime? now,
    bool randomizeTimestamps = true,
  }) => _wrapFor(peer, rumor, _generation, now: now, randomizeTimestamps: randomizeTimestamps);

  /// The chat on screen: its messages are not counted as unread.
  String? get openChat => _openChat;
  set openChat(String? peerPubkey) => _openChat = peerPubkey?.trim().toLowerCase();

  Stream<ConnectionStatus> get status => _statusController.stream;
  ConnectionStatus get currentStatus => _status;

  /// New incoming messages, after they were saved.
  Stream<IncomingMessage> get incoming => _incomingController.stream;

  /// Module 7: signaling messages for direct file transfers.
  Stream<IncomingSignal> get signals => _signalController.stream;

  /// A signal older than this (or this far in the future) is a replay.
  static const Duration maxSignalAge = Duration(minutes: 5);

  bool get isRunning => _running;

  /// Our public key (64 lowercase hex).
  String get publicKeyHex => _keys.publicKeyHex;

  /// Module 5: our relays now.
  List<String> get relays => _relays;

  /// Module 5: sets how the next [start] connects: our [relays], the
  /// relays of our kind 10050 and the WebSocket [connector] (direct or
  /// through Tor). Only while stopped.
  void useNetwork({
    required List<String> relays,
    List<String>? inboxRelays,
    RelayConnector? connector,
    Duration connectTimeout = const Duration(seconds: 15),
  }) {
    if (_running) throw StateError('MessagingEngine is running');
    _relays = List<String>.unmodifiable(relays);
    _inboxRelays = List<String>.unmodifiable(inboxRelays ?? relays);
    _connector = connector;
    _connectTimeout = connectTimeout;
  }

  /// Module 5: replaces our relays while running (the weekly relay update):
  /// new relays get the inbox and every other subscription, removed ones
  /// are closed. Our kind 10050 does not change.
  void updateRelays(List<String> relays) {
    _relays = List<String>.unmodifiable(relays);
    _pool?.setRelays(relays);
  }

  /// Module 8: our kind 10050 lists [relays] from now on (the user added or
  /// removed a relay of their own). Published again at once when running,
  /// else on the next start.
  Future<void> updateInboxRelays(List<String> relays) async {
    if (relays.length == _inboxRelays.length &&
        Iterable<int>.generate(relays.length).every((i) => relays[i] == _inboxRelays[i])) {
      return;
    }
    _inboxRelays = List<String>.unmodifiable(relays);
    final generation = _generation;
    try {
      await _store.setInboxRelayListPublished(false);
    } catch (_) {
      return;
    }
    if (_running && _status == ConnectionStatus.connected) {
      unawaited(_publishRelayListIfNeeded(generation, force: true));
    }
  }

  /// Our kind 10050 now.
  List<String> get inboxRelays => _inboxRelays;

  /// Module 4: [client] is told about the pool from now on (at once when
  /// the engine already runs).
  void addPoolClient(RelayPoolClient client) {
    if (_poolClients.contains(client)) return;
    _poolClients.add(client);
    final pool = _pool;
    if (_running && pool != null) {
      client.poolStarted(pool);
      if (_status == ConnectionStatus.connected) client.poolConnected();
    }
  }

  /// Module 4: incoming rumors of [kind] go to [handler]. The kinds the
  /// engine handles itself (14, 15, key confirmations, friends
  /// 1816-1819, file signals 1822) cannot be taken over. Groups use 1820
  /// and 1821.
  void setRumorHandler(int kind, RumorHandler handler) {
    if (kind == NostrKinds.chatMessage ||
        kind == NostrKinds.fileMessage ||
        kind == NostrKinds.hahaKeyConfirmation ||
        (kind >= NostrKinds.hahaFriendRequest && kind <= NostrKinds.hahaFriendDecline) ||
        kind == NostrKinds.hahaFileSignal ||
        kind == NostrKinds.reaction) {
      throw ArgumentError('Kind $kind is handled by the engine');
    }
    _rumorHandlers[kind] = handler;
  }

  /// Module 4: gift-wraps [rumor] (ours, unsigned) to [peerPubkey] and
  /// publishes it to our relays plus the peer's inbox relays, like a
  /// private message but without storing anything (group invites are
  /// stored and retried by their own engine). True when a relay accepted it
  /// within the send timeout; false when not running.
  Future<bool> sendRumor(String peerPubkey, NostrEvent rumor) async {
    final generation = _generation;
    if (!_isCurrent(generation)) return false;
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw ArgumentError(l10n.invalidPublicKey);
    final elapsed = Stopwatch()..start();
    final inbox = await _peerInboxRelays(peer, generation);
    final pool = _pool;
    if (!_isCurrent(generation) || pool == null) return false;
    final NostrEvent wrap;
    try {
      wrap = await _wrapFor(peer, rumor, generation);
    } on NoPrekeyBundleException {
      return false;
    }
    final remaining = _sendTimeout - elapsed.elapsed;
    if (remaining <= Duration.zero) return false;
    return pool.publish(wrap, extraRelays: inbox, timeout: remaining);
  }

  /// Module 7: sends the signaling [content] (JSON) to [peerPubkey] as rumor
  /// kind 1822 in an ephemeral gift wrap (kind 21059): relays pass it on to
  /// the peer if the peer is online now, and never store it. Our relays and
  /// the peer's inbox relays get it. True when a relay accepted it.
  Future<bool> sendSignal(String peerPubkey, String content) async {
    final generation = _generation;
    if (!_isCurrent(generation)) return false;
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw ArgumentError(l10n.invalidPublicKey);
    final elapsed = Stopwatch()..start();
    final inbox = await _peerInboxRelays(peer, generation);
    final pool = _pool;
    if (!_isCurrent(generation) || pool == null) return false;
    final rumor = NostrEvent.rumor(
      pubkey: _keys.publicKeyHex,
      kind: NostrKinds.hahaFileSignal,
      tags: <List<String>>[
        <String>['p', peer],
      ],
      content: content,
      createdAt: _nowSeconds(),
    );
    if (!GiftWrap.fitsInWrap(rumor)) throw ArgumentError(l10n.signalTooLong);
    final NostrEvent wrap;
    try {
      wrap = await _wrapFor(
        peer,
        rumor,
        generation,
        kind: NostrKinds.ephemeralGiftWrap,
        randomizeTimestamps: false,
        // Never stored by relays: nothing to expire or delete.
        shareWrapKey: false,
        expires: false,
      );
    } on NoPrekeyBundleException {
      return false;
    }
    final remaining = _sendTimeout - elapsed.elapsed;
    if (remaining <= Duration.zero) return false;
    return pool.publish(wrap, extraRelays: inbox, timeout: remaining);
  }

  /// Connects to the relays, opens the inbox, re-sends pending messages and
  /// publishes our inbox relay list if it was never accepted. Idempotent.
  Future<void> start() async {
    if (_disposed) throw StateError('MessagingEngine was disposed');
    if (_running) return;
    _running = true;
    final generation = ++_generation;
    _inFlight = <String>{};
    final pool = RelayPool(
      relays: _relays,
      connector: _connector,
      signer: _sign,
      connectTimeout: _connectTimeout,
    );
    _pool = pool;
    _poolStatusSub = pool.status.listen((status) => _onPoolStatus(status, generation));
    pool.start();
    _setStatus(pool.currentStatus);
    for (final client in List<RelayPoolClient>.of(_poolClients)) {
      client.poolStarted(pool);
    }

    var lastSync = 0;
    try {
      lastSync = await _store.lastInboxSync();
    } catch (_) {
      // Fall back to the last 24 hours (the timestamp shift).
    }
    if (_bundlePublished.isCompleted) _bundlePublished = Completer<void>();
    try {
      await _loadCrypto();
    } catch (_) {
      // Without our prekeys nobody can start a session with us; existing
      // sessions still work from memory.
    }
    if (!_isCurrent(generation)) return;
    // Relays only check event ids: most wraps are copies already handled, and
    // a new wrap's signature is checked once in _handleWrap. All pages: a
    // relay may return only the newest 500 wraps of the window.
    late final String subId;
    subId = _inboxSubId = pool.subscribe(
      _inboxFilters(lastSync),
      verifySignatures: false,
      allPages: true,
      eoseTimeout: _inboxEoseWait,
      onEvent: (event, _) => _enqueue(() => _handleWrap(event, generation)),
      onEose: (relayUrl) {
        // Each relay is asked again from its own last EOSE (after a
        // reconnect), never from another relay's: a relay that connected
        // late or was cut off may hold wraps the others do not have.
        if (!_isCurrent(generation)) return;
        final filters = _inboxFilters(_nowSeconds());
        pool.updateFilters(subId, filters, relayUrl: relayUrl);
      },
      onAllDone: () {
        final syncedAt = _nowSeconds();
        // Queued after the wraps received so far, so a crash cannot skip them.
        _enqueue(() => _saveInboxSync(syncedAt, generation));
      },
    );
    // Module 7: signaling for direct file transfers. Ephemeral wraps are
    // never stored, so only the ones sent from now on arrive.
    _signalSubId = pool.subscribe(
      _signalFilters(),
      verifySignatures: false,
      onEvent: (event, _) => unawaited(_handleSignalWrap(event, generation)),
    );
    // 28/11/2026: the receive keys change at UTC midnight.
    _dayTimer?.cancel();
    _dayTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!_isCurrent(generation)) return;
      if (_today() != _addressDay) unawaited(_onAddressesChanged(generation));
      // Prekeys rotate daily: a new bundle is published when they change.
      unawaited(_rotatePrekeysIfDue(generation));
    });
    unawaited(_publishBundleIfNeeded(generation));
    unawaited(_publishRelayListIfNeeded(generation));
    unawaited(_resendPending(generation));
  }

  /// Closes every relay connection. Messages still being sent stay pending
  /// and are sent again by the next [start].
  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _generation++;
    final statusSub = _poolStatusSub;
    _poolStatusSub = null;
    _dayTimer?.cancel();
    _dayTimer = null;
    _inboxSubId = null;
    _signalSubId = null;
    final pool = _pool;
    _pool = null;
    _setStatus(ConnectionStatus.offline);
    for (final client in List<RelayPoolClient>.of(_poolClients)) {
      client.poolStopped();
    }
    await statusSub?.cancel();
    await pool?.close();
    // 28/11/2026: received events already being saved finish first, so
    // nothing writes to the database once stop returns (a database closed
    // under a running write crashed the test process inside libisar).
    await _queue.timeout(const Duration(seconds: 5), onTimeout: () {});
  }

  /// [stop] and close the streams. The engine cannot be started again.
  Future<void> dispose() async {
    if (_disposed) return;
    await stop();
    _disposed = true;
    await _statusController.close();
    await _incomingController.close();
    await _signalController.close();
  }

  // --- public API; the work is done in the part files ---

  /// Saves [text] for [peerPubkey] as pending and returns the message id at
  /// once; publishing happens in the background (`messaging_engine_sending.dart`).
  Future<String> sendText(String peerPubkey, String text, {String? replyTo}) =>
      _sendText(peerPubkey, text, replyTo: replyTo);

  /// 26/11/2026: our emoji reaction to [messageId] in the chat with
  /// [peerPubkey]; an empty [emoji] takes it back.
  Future<void> sendReaction(String peerPubkey, String messageId, String emoji) =>
      _sendReaction(peerPubkey, messageId, emoji);

  /// Module 3: the "key confirmed" notice (rumor kind 1815) for [peerPubkey].
  Future<String> sendKeyConfirmation(String peerPubkey) => _sendKeyConfirmation(peerPubkey);

  /// Module 7: turns the file draft [draftId] into a kind-15 message and
  /// sends it. Null when the draft is gone.
  Future<String?> sendFile(
    String draftId,
    String peerPubkey,
    FileAttachment attachment,
    DateTime createdAt,
  ) => _sendFile(draftId, peerPubkey, attachment, createdAt);

  /// Sends a failed message again (same rumor, so the same message id).
  Future<void> retry(String messageId) => _retry(messageId);

  /// Module 6: sends a friend request (or accepts theirs), see
  /// `messaging_engine_friends.dart`.
  Future<String?> sendFriendRequest(String peerPubkey) => _sendFriendRequest(peerPubkey);

  /// Module 6: accepts the friend request of [peerPubkey].
  Future<String?> acceptFriendRequest(String peerPubkey) => _acceptFriendRequest(peerPubkey);

  /// Module 6: declines the friend request of [peerPubkey].
  Future<String?> declineFriendRequest(String peerPubkey) => _declineFriendRequest(peerPubkey);

  /// Module 6: ends the friendship with [peerPubkey] or withdraws our request.
  Future<String?> removeFriend(String peerPubkey, {bool keepNotice = true}) =>
      _removeFriend(peerPubkey, keepNotice: keepNotice);

  /// True when [wrap] is outside the receive window or past its NIP-40
  /// expiration (`messaging_engine_receiving.dart`).
  bool isOutsideReceiveWindow(NostrEvent wrap) => _isOutsideReceiveWindow(wrap);

  /// Module 6: trạng thái mới khi nhận tin bạn bè [kind] lúc đang ở
  /// [current]. Null: tin không hợp lệ lúc này, bỏ qua.
  static FriendTransition? friendTransition(int kind, FriendState current) {
    switch (kind) {
      case NostrKinds.hahaFriendRequest:
        return switch (current) {
          FriendState.none || FriendState.requestReceived => const FriendTransition(
            FriendState.requestReceived,
            ChatNotice.friendRequest,
          ),
          // Cùng mời nhau, hoặc người kia không nhận được lời đồng ý trước.
          FriendState.requestSent || FriendState.friends => const FriendTransition(
            FriendState.friends,
            ChatNotice.friendRequest,
            reply: true,
          ),
        };
      case NostrKinds.hahaFriendAccept:
        return current == FriendState.requestSent || current == FriendState.friends
            ? const FriendTransition(FriendState.friends, ChatNotice.friendAccepted)
            : null;
      case NostrKinds.hahaFriendDecline:
        return current == FriendState.requestSent
            ? const FriendTransition(FriendState.none, ChatNotice.friendDeclined)
            : null;
      case NostrKinds.hahaFriendRemove:
        return switch (current) {
          FriendState.none => null,
          FriendState.requestReceived => const FriendTransition(
            FriendState.none,
            ChatNotice.friendRequestCancelled,
          ),
          FriendState.requestSent ||
          FriendState.friends => const FriendTransition(FriendState.none, ChatNotice.friendRemoved),
        };
    }
    return null;
  }

  // --- helpers ---

  void _onPoolStatus(ConnectionStatus status, int generation) {
    if (!_isCurrent(generation)) return;
    final wasConnected = _status == ConnectionStatus.connected;
    _setStatus(status);
    if (status == ConnectionStatus.connected && !wasConnected) {
      unawaited(_resendPending(generation));
      unawaited(_publishRelayListIfNeeded(generation));
      for (final key in _pendingReactions.keys.toList()) {
        unawaited(_flushReaction(key, generation));
      }
      for (final client in List<RelayPoolClient>.of(_poolClients)) {
        client.poolConnected();
      }
    }
  }

  void _setStatus(ConnectionStatus status) {
    if (_status == status) return;
    _status = status;
    if (!_statusController.isClosed) _statusController.add(status);
  }

  bool _isCurrent(int generation) => _running && generation == _generation;

  NostrEvent _sign({
    required int kind,
    required List<List<String>> tags,
    required String content,
    required int createdAt,
  }) => NostrEvent.signed(
    keys: _keys,
    kind: kind,
    tags: tags,
    content: content,
    createdAt: createdAt,
  );

  int _nowSeconds() => _clock().millisecondsSinceEpoch ~/ 1000;
}

/// Unix seconds to a local [DateTime].
DateTime _fromSeconds(int seconds) => DateTime.fromMillisecondsSinceEpoch(seconds * 1000);

/// Trimmed, at most [maxNicknameLength] characters, null when empty.
String? _cleanNickname(String? raw) {
  if (raw == null) return null;
  // Control characters and bidi overrides could be used to fake a name.
  var name = raw
      .replaceAll(RegExp(r'[\u0000-\u001f\u007f-\u009f]'), ' ')
      .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '')
      .trim();
  if (name.runes.length > MessagingEngine.maxNicknameLength) {
    name = String.fromCharCodes(name.runes.take(MessagingEngine.maxNicknameLength)).trim();
  }
  return name.isEmpty ? null : name;
}

/// Members of the rumor's room other than [sender] (NIP-17: the room is
/// the author plus the p tags). Other clients may repeat a p tag, include
/// the author, add a relay hint or write the hex in uppercase; a kind 14
/// without p tag is taken as addressed to us (the wrap is).
Set<String> _otherMembers(NostrEvent rumor, String sender) =>
    <String>{for (final p in rumor.tagValues('p')) p.trim().toLowerCase()}..remove(sender);
