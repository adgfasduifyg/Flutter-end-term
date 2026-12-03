import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/display_name.dart';
import '../domain/chat_models.dart';
import '../domain/chat_notice.dart';
import '../domain/file_models.dart';
import '../domain/services.dart';
import '../messaging/file_message_codec.dart';
import '../messaging/message_store.dart';
import '../messaging/messaging_engine.dart';
import '../messaging/relay_defaults.dart';
import '../nostr/keys.dart';
import '../nostr/relay/relay_connection.dart';
import '../p2p/signal_channel.dart';
import '../l10n/l10n.dart';

/// Module 4: told when the messaging engine is created (before it starts,
/// so it can add a [RelayPoolClient]) and before it is disposed.
abstract class MessagingEngineObserver {
  void engineCreated(MessagingEngine engine, NostrKeyPair keys);
  void engineDisposed(MessagingEngine engine);
}

/// Module 5: how the engine connects: our relays, the relays of our kind
/// 10050 and the WebSocket connector (direct or through Tor).
class EngineNetwork {
  const EngineNetwork({
    required this.relays,
    required this.inboxRelays,
    this.connector,
    this.connectTimeout = const Duration(seconds: 15),
  });

  final List<String> relays;
  final List<String> inboxRelays;
  final RelayConnector? connector;
  final Duration connectTimeout;
}

/// Module 5: gives each new engine its [EngineNetwork], once it is ready
/// (Tor started, when the user chose Tor). Returns null when [cancelled]
/// became true while waiting.
abstract class EngineNetworkProvider {
  Future<EngineNetwork?> prepare({required bool Function() cancelled});
}

/// [MessagingService] on top of the pure-Dart [MessagingEngine]: mirrors the
/// connection status into a [ValueNotifier] and shows a notification for
/// each new message whose chat is not on screen.
///
/// Module 7: also the [SignalChannel] of direct file transfers (signals of
/// every engine, across restarts).
class MessagingServiceImpl implements MessagingService, SignalChannel {
  MessagingServiceImpl({
    required this._store,
    required this._loadKeys,
    required this._nickname,
    required this._notifications,
    required this._hideNotificationContent,
    required this._resolveDisplayName,
    this._relays = RelayDefaults.relays,
    this._engineFactory,
    this._network,
  });

  final MessageStore _store;
  final Future<NostrKeyPair?> Function() _loadKeys;
  final ValueListenable<String?> _nickname;
  final NotificationService _notifications;
  final ValueListenable<bool> _hideNotificationContent;
  final Future<String> Function(String peerPubkey) _resolveDisplayName;
  final List<String> _relays;
  final MessagingEngine Function(NostrKeyPair keys)? _engineFactory;

  /// Module 5: relays and Tor (`RelayServiceImpl`); null in older tests,
  /// which connect directly to [_relays].
  final EngineNetworkProvider? _network;

  final ValueNotifier<ConnectionStatus> _status = ValueNotifier<ConnectionStatus>(
    ConnectionStatus.offline,
  );

  /// Ids of new incoming file messages; kept across engine restarts.
  final StreamController<String> _incomingFiles = StreamController<String>.broadcast();

  /// Module 7: signaling for direct file transfers, across engine restarts.
  final StreamController<IncomingSignal> _signals = StreamController<IncomingSignal>.broadcast();
  StreamSubscription<IncomingSignal>? _signalSub;

  MessagingEngine? _engine;
  StreamSubscription<ConnectionStatus>? _statusSub;
  StreamSubscription<IncomingMessage>? _incomingSub;
  Future<void>? _starting;
  String? _openChat;
  final List<MessagingEngineObserver> _observers = <MessagingEngineObserver>[];

  /// Incremented by [stop], so a start still loading the keys gives up.
  int _generation = 0;

  @override
  ValueListenable<ConnectionStatus> get connectionStatus => _status;

  @override
  Stream<String> get incomingFiles => _incomingFiles.stream;

  @override
  Stream<IncomingSignal> get signals => _signals.stream;

  @override
  Future<bool> sendSignal(String peerPubkey, String content) async {
    final engine = _engine;
    if (engine == null || !engine.isRunning) return false;
    return engine.sendSignal(peerPubkey, content);
  }

  /// Module 4: [observer] hears about every engine from now on (at once
  /// about the running one).
  void addEngineObserver(MessagingEngineObserver observer) {
    if (_observers.contains(observer)) return;
    _observers.add(observer);
    final engine = _engine;
    final keys = _engineKeys;
    if (engine != null && keys != null) observer.engineCreated(engine, keys);
  }

  NostrKeyPair? _engineKeys;

  /// The running engine, if any (for tests).
  @visibleForTesting
  MessagingEngine? get engine => _engine;

  /// Module 5: started (or starting), so a Tor change must reconnect.
  bool get isActive => _engine != null || _starting != null;

  @override
  Future<void> start() {
    if (_engine != null) return Future<void>.value();
    return _starting ??= _start().whenComplete(() => _starting = null);
  }

  Future<void> _start() async {
    final generation = _generation;
    NostrKeyPair? keys;
    try {
      keys = await _loadKeys();
    } catch (_) {
      // Secure storage unreadable: same as no identity.
      keys = null;
    }
    // No identity yet (onboarding not done, or after a wipe): stay offline.
    if (keys == null || generation != _generation || _engine != null) return;
    final engine =
        _engineFactory?.call(keys) ??
        MessagingEngine(
          store: _store,
          keys: keys,
          relays: _relays,
          nickname: () => _nickname.value,
        );
    engine.openChat = _openChat;
    _engine = engine;
    _engineKeys = keys;
    for (final observer in List<MessagingEngineObserver>.of(_observers)) {
      observer.engineCreated(engine, keys);
    }
    _statusSub = engine.status.listen((status) => _status.value = status);
    _incomingSub = engine.incoming.listen(_onIncoming);
    _signalSub = engine.signals.listen((signal) {
      if (!_signals.isClosed) _signals.add(signal);
    });
    final network = _network;
    if (network == null) {
      await engine.start();
      if (identical(_engine, engine)) _status.value = engine.currentStatus;
      return;
    }
    // Module 5: Tor may take a while to start. The engine already exists,
    // so messages sent meanwhile are stored as pending (clock icon) and go
    // out once the relays are connected, in the background.
    _status.value = ConnectionStatus.connecting;
    unawaited(_connectWhenReady(engine, network, generation));
  }

  Future<void> _connectWhenReady(
    MessagingEngine engine,
    EngineNetworkProvider network,
    int generation,
  ) async {
    bool stale() => generation != _generation || !identical(_engine, engine);
    EngineNetwork? setup;
    try {
      setup = await network.prepare(cancelled: stale);
    } catch (_) {
      setup = null;
    }
    if (setup == null || stale()) return;
    engine.useNetwork(
      relays: setup.relays,
      inboxRelays: setup.inboxRelays,
      connector: setup.connector,
      connectTimeout: setup.connectTimeout,
    );
    try {
      await engine.start();
    } catch (_) {
      // Disposed by stop() meanwhile.
      return;
    }
    if (!stale()) _status.value = engine.currentStatus;
  }

  @override
  Future<void> stop() async {
    _generation++;
    final starting = _starting;
    if (starting != null) {
      try {
        await starting;
      } catch (_) {}
    }
    final engine = _engine;
    _engine = null;
    _engineKeys = null;
    if (engine != null) {
      for (final observer in List<MessagingEngineObserver>.of(_observers)) {
        observer.engineDisposed(engine);
      }
    }
    await _statusSub?.cancel();
    await _incomingSub?.cancel();
    await _signalSub?.cancel();
    _statusSub = null;
    _incomingSub = null;
    _signalSub = null;
    _status.value = ConnectionStatus.offline;
    await engine?.dispose();
  }

  @override
  Future<String> sendText(String peerPubkey, String text, {String? replyTo}) async {
    return (await _requireEngine()).sendText(peerPubkey, text, replyTo: replyTo);
  }

  @override
  Future<void> sendReaction(String peerPubkey, String messageId, String emoji) async {
    await (await _requireEngine()).sendReaction(peerPubkey, messageId, emoji);
  }

  @override
  Future<void> retry(String messageId) async {
    await (await _requireEngine()).retry(messageId);
  }

  @override
  Future<String?> sendFile(
    String draftId,
    String peerPubkey,
    FileAttachment attachment,
    DateTime createdAt,
  ) async {
    return (await _requireEngine()).sendFile(draftId, peerPubkey, attachment, createdAt);
  }

  @override
  Future<String> sendKeyConfirmation(String peerPubkey) async {
    return (await _requireEngine()).sendKeyConfirmation(peerPubkey);
  }

  @override
  Future<void> sendFriendRequest(String peerPubkey) async {
    await (await _requireEngine()).sendFriendRequest(peerPubkey);
  }

  @override
  Future<void> acceptFriendRequest(String peerPubkey) async {
    await (await _requireEngine()).acceptFriendRequest(peerPubkey);
  }

  @override
  Future<void> declineFriendRequest(String peerPubkey) async {
    await (await _requireEngine()).declineFriendRequest(peerPubkey);
  }

  @override
  Future<void> removeFriend(String peerPubkey, {bool keepNotice = true}) async {
    await (await _requireEngine()).removeFriend(peerPubkey, keepNotice: keepNotice);
  }

  @override
  set openChat(String? peerPubkey) {
    _openChat = peerPubkey;
    _engine?.openChat = peerPubkey;
    if (peerPubkey != null) unawaited(_quietly(() => _notifications.cancelForChat(peerPubkey)));
  }

  Future<MessagingEngine> _requireEngine() async {
    if (_engine == null) await start();
    final engine = _engine;
    if (engine == null) throw StateError(l10n.noIdentityToSendMessagesYet);
    return engine;
  }

  Future<void> _onIncoming(IncomingMessage message) async {
    // Module 2: the file service downloads every new file, chat open or not.
    if (message.attachment != null && !_incomingFiles.isClosed) {
      _incomingFiles.add(message.messageId);
    }
    if (!message.countedAsUnread || _isOpen(message.peerPubkey)) return;
    final generation = _generation;
    String senderName;
    try {
      senderName = await _resolveDisplayName(message.peerPubkey);
    } catch (_) {
      senderName = displayNameFor(
        publicKeyHex: message.peerPubkey,
        peerNickname: message.peerNickname,
      );
    }
    // The chat may have been opened, or messaging stopped (panic wipe),
    // while the name was resolved.
    if (generation != _generation || _isOpen(message.peerPubkey)) return;
    await _quietly(
      () => _notifications.showIncomingMessage(
        peerPubkey: message.peerPubkey,
        senderName: senderName,
        // A file shows "Tệp: <name>", not its download link; a key
        // confirmation shows "Đã xác nhận khoá của bạn".
        text: message.notice != ChatNotice.none
            ? chatNoticePreview(message.notice, fromMe: false)
            : message.attachment == null
            ? message.text
            : FileMessageCodec.previewOf(message.attachment!),
        hideContent: _hideNotificationContent.value,
      ),
    );
  }

  bool _isOpen(String peerPubkey) => _openChat?.toLowerCase() == peerPubkey;

  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Notifications are best effort.
    }
  }
}
