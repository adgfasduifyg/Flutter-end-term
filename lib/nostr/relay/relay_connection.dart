import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../kinds.dart';
import '../nostr_event.dart';

/// Connection state of one relay.
enum RelayStatus { disconnected, connecting, connected }

/// Opens the WebSocket to a relay. Tests pass their own to reach a local
/// fake relay; the channel's `ready` future tells when it is open.
typedef RelayConnector = WebSocketChannel Function(Uri uri);

/// Signs an event with the user's key (used for the NIP-42 AUTH event).
typedef RelaySigner = FutureOr<NostrEvent> Function({
  required int kind,
  required List<List<String>> tags,
  required String content,
  required int createdAt,
});

/// NIP-01 filters, e.g. `{"kinds": [1059], "#p": [pubkey]}`.
typedef RelayFilters = List<Map<String, dynamic>>;

/// User-Agent sent when a relay WebSocket is opened. Dart's default
/// ("Dart/3.x (dart:io)") tells every relay which toolkit the app is built
/// with, which helps tell Haha users apart from other Nostr users. This
/// generic value says nothing about the user or the app.
const String relayUserAgent = 'Mozilla/5.0';

/// Default connector: dart:io WebSocket. The ping detects dead connections
/// (for example after the phone changed network) without waking the radio
/// too often. The User-Agent is set on dart:io's own shared WebSocket client
/// rather than on a client of ours, so tests that replace HTTP clients keep
/// working as before.
WebSocketChannel defaultRelayConnector(Uri uri) {
  WebSocket.userAgent = relayUserAgent;
  return IOWebSocketChannel.connect(
    uri,
    pingInterval: const Duration(seconds: 60),
    connectTimeout: const Duration(seconds: 15),
  );
}

/// Answer of a relay to a published event (NIP-01 "OK"), or a timeout.
class PublishResult {
  const PublishResult({required this.accepted, required this.message, this.timedOut = false});

  /// No answer before the deadline.
  const PublishResult.timeout() : accepted = false, message = 'timeout', timedOut = true;

  final bool accepted;

  /// Relay message, e.g. "duplicate:" or "auth-required: ...".
  final String message;
  final bool timedOut;

  @override
  String toString() => 'PublishResult($accepted, $message)';
}

/// One WebSocket to one relay (NIP-01 + NIP-42 AUTH).
///
/// Reconnects by itself with exponential backoff (1 s doubling to 60 s, with
/// jitter, reset once a connection stayed open for [stableAfter]) and sends
/// the active subscriptions and unanswered publishes again after each
/// reconnect.
/// Invalid input from the relay (bad JSON, huge frames, events with a wrong
/// id or signature, unknown subscriptions) is dropped, never thrown.
class RelayConnection {
  RelayConnection(
    this.url, {
    RelayConnector? connector,
    this.signer,
    this.eagerAuth = true,
    this.initialBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 60),
    this.connectTimeout = const Duration(seconds: 15),
    this.stableAfter = const Duration(seconds: 15),
    DateTime Function()? clock,
    Random? random,
  }) : _connector = connector ?? defaultRelayConnector,
       _clock = clock ?? DateTime.now,
       _random = random ?? Random();

  /// Frames larger than this are ignored.
  static const int maxFrameBytes = 1024 * 1024;

  /// NIP-42 prefix of OK and CLOSED messages that ask for AUTH.
  static const String authRequiredPrefix = 'auth-required:';

  /// Added to a subscription id to fetch its older stored events.
  static const String olderPagesSuffix = ':older';

  /// Most older pages fetched for one subscription after one REQ.
  static const int maxOlderPages = 20;

  final String url;

  /// Signs the NIP-42 AUTH event. Without it AUTH challenges are ignored.
  final RelaySigner? signer;

  /// Answer an AUTH challenge at once. When false, AUTH is only sent after
  /// the relay refused a REQ or an EVENT with "auth-required:", so a relay we
  /// only publish to does not learn who we are unless it insists.
  final bool eagerAuth;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final Duration connectTimeout;

  /// A connection that stayed open this long resets the backoff. A relay
  /// that accepts and drops us at once is retried with a growing delay.
  final Duration stableAfter;

  final RelayConnector _connector;
  final DateTime Function() _clock;
  final Random _random;

  final StreamController<RelayStatus> _statusController = StreamController<RelayStatus>.broadcast();
  final StreamController<String> _noticeController = StreamController<String>.broadcast();
  RelayStatus _status = RelayStatus.disconnected;

  final Map<String, _Subscription> _subs = <String, _Subscription>{};
  final Map<String, _PendingPublish> _publishes = <String, _PendingPublish>{};

  /// True between [connect] and [close]: the connection is kept open.
  bool _active = false;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSub;
  Timer? _reconnectTimer;
  int _attempt = 0;

  /// Runs while the current socket is open (see [stableAfter]).
  final Stopwatch _openFor = Stopwatch();

  /// Incremented for every new socket, so callbacks of an old one are ignored.
  int _connectionId = 0;

  // NIP-42 state, reset for every connection.
  String? _challenge;
  String? _authEventId;
  bool _authenticated = false;

  RelayStatus get currentStatus => _status;

  /// Emits every status change.
  Stream<RelayStatus> get status => _statusController.stream;

  /// NOTICE messages from the relay (human-readable, for debugging).
  Stream<String> get notices => _noticeController.stream;

  /// True after the relay accepted our AUTH event on this connection.
  bool get isAuthenticated => _authenticated;

  /// Module 5: how long the last successful connection took to open (DNS,
  /// TCP, TLS and the WebSocket upgrade; through Tor also the circuit).
  Duration? get lastOpenLatency => _lastOpenLatency;
  Duration? _lastOpenLatency;

  /// Ids of the active subscriptions.
  Iterable<String> get subscriptionIds => _subs.keys;

  /// Opens the connection and keeps it open until [close]. Idempotent.
  void connect() {
    if (_active) return;
    _active = true;
    _attempt = 0;
    unawaited(_open());
  }

  /// Closes the socket and stops reconnecting. Unanswered publishes complete
  /// as rejected ("closed") and all subscriptions are forgotten. [connect]
  /// may be called again later.
  Future<void> close() async {
    _active = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _connectionId++;
    final channel = _channel;
    _channel = null;
    final sub = _channelSub;
    _channelSub = null;
    _resetAuth();
    for (final pending in _publishes.values.toList()) {
      _finish(pending, const PublishResult(accepted: false, message: 'closed'));
    }
    _subs.clear();
    _setStatus(RelayStatus.disconnected);
    await sub?.cancel();
    await _closeChannel(channel);
  }

  /// Sends [event] and completes with the relay's OK answer, or a timeout
  /// result after [timeout]. While disconnected the event waits and is sent
  /// as soon as the connection is open. A rejection with "auth-required:" is
  /// retried once after AUTH succeeded. Publishing the same event twice
  /// before the answer shares the same result.
  Future<PublishResult> publish(
    NostrEvent event, {
    Duration timeout = const Duration(seconds: 10),
  }) {
    final existing = _publishes[event.id];
    if (existing != null) return existing.completer.future;
    final pending = _PendingPublish(event);
    _publishes[event.id] = pending;
    pending.timer = Timer(timeout, () => _finish(pending, const PublishResult.timeout()));
    if (_status == RelayStatus.connected) _sendEvent(pending);
    return pending.completer.future;
  }

  /// Starts (or replaces) subscription [subId]. Events that fail
  /// [NostrEvent.verify] are dropped. [onEose] runs after the stored events
  /// (again after each reconnect). [onClosed] runs when the relay closed the
  /// subscription for good (after the AUTH retry, if any).
  ///
  /// With [verifySignatures] false only the id is checked against the
  /// content (cheap); the caller must verify the signature before trusting
  /// the event. Useful when most events are already known by id.
  ///
  /// With [allPages] true, stored events are fetched page by page: many
  /// relays (strfry: 500) return only the newest events of a filter without
  /// limit. After the EOSE, older events are asked with `until` set to the
  /// oldest one received, until a page brings nothing older; [onEose] runs
  /// after the last page.
  void subscribe(
    String subId,
    RelayFilters filters, {
    required void Function(NostrEvent event) onEvent,
    void Function()? onEose,
    void Function(String reason)? onClosed,
    bool verifySignatures = true,
    bool allPages = false,
  }) {
    final old = _subs[subId];
    if (old != null) _stopOlderPages(old);
    final sub = _Subscription(
      subId,
      filters,
      onEvent,
      onEose,
      onClosed,
      verifySignatures: verifySignatures,
      allPages: allPages,
    );
    _subs[subId] = sub;
    if (_status == RelayStatus.connected) _sendReq(sub);
  }

  /// Changes the filters used the next time the REQ is sent (after a
  /// reconnect or AUTH), without sending anything now.
  void updateFilters(String subId, RelayFilters filters) {
    _subs[subId]?.filters = filters;
  }

  /// 28/11/2026: replaces the filters of [subId] and, when connected, asks
  /// again at once (a REQ with the same id replaces the old one, NIP-01).
  /// Used when the set of keys we receive on changes.
  void resubscribe(String subId, RelayFilters filters) {
    final sub = _subs[subId];
    if (sub == null) return;
    sub.filters = filters;
    if (_status == RelayStatus.connected) _sendReq(sub);
  }

  /// Stops subscription [subId] (sends CLOSE).
  void unsubscribe(String subId) {
    final sub = _subs.remove(subId);
    if (sub == null) return;
    _stopOlderPages(sub);
    if (_status == RelayStatus.connected) _send(<Object>['CLOSE', subId]);
  }

  // --- connection ---

  Future<void> _open() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final id = ++_connectionId;
    _setStatus(RelayStatus.connecting);
    WebSocketChannel? channel;
    final opening = Stopwatch()..start();
    try {
      channel = _connector(Uri.parse(url));
      await channel.ready.timeout(connectTimeout);
    } catch (_) {
      unawaited(_closeChannel(channel));
      if (id == _connectionId && _active) _scheduleReconnect();
      return;
    }
    if (id != _connectionId || !_active) {
      unawaited(_closeChannel(channel));
      return;
    }
    _channel = channel;
    _lastOpenLatency = opening.elapsed;
    _openFor
      ..reset()
      ..start();
    _resetAuth();
    _channelSub = channel.stream.listen(
      (dynamic data) => _onFrame(id, data),
      onError: (Object _) => _onConnectionLost(id),
      onDone: () => _onConnectionLost(id),
      cancelOnError: true,
    );
    _setStatus(RelayStatus.connected);
    for (final sub in _subs.values.toList()) {
      sub.authRetried = false;
      sub.waitingAuth = false;
      _sendReq(sub);
    }
    for (final pending in _publishes.values.toList()) {
      pending.authRetried = false;
      pending.waitingAuth = false;
      _sendEvent(pending);
    }
  }

  void _onConnectionLost(int id) {
    if (id != _connectionId) return;
    _openFor.stop();
    if (_openFor.elapsed >= stableAfter) _attempt = 0;
    final channel = _channel;
    _channel = null;
    _channelSub = null;
    _resetAuth();
    unawaited(_closeChannel(channel));
    if (_active) {
      _scheduleReconnect();
    } else {
      _setStatus(RelayStatus.disconnected);
    }
  }

  void _scheduleReconnect() {
    _setStatus(RelayStatus.disconnected);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_nextBackoff(), () {
      _reconnectTimer = null;
      if (_active) unawaited(_open());
    });
  }

  /// initialBackoff * 2^attempt, capped at [maxBackoff], with +/-20% jitter.
  Duration _nextBackoff() {
    final base = initialBackoff.inMicroseconds * pow(2, min(_attempt, 20));
    _attempt++;
    final capped = min(base.toDouble(), maxBackoff.inMicroseconds.toDouble());
    final jittered = capped * (0.8 + 0.4 * _random.nextDouble());
    return Duration(microseconds: min(jittered, maxBackoff.inMicroseconds.toDouble()).round());
  }

  static Future<void> _closeChannel(WebSocketChannel? channel) async {
    if (channel == null) return;
    try {
      await channel.sink.close().timeout(const Duration(seconds: 1));
    } catch (_) {
      // Already closed or never opened.
    }
  }

  void _setStatus(RelayStatus status) {
    if (_status == status) return;
    _status = status;
    _statusController.add(status);
  }

  void _send(List<Object?> message) {
    final channel = _channel;
    if (channel == null) return;
    try {
      channel.sink.add(jsonEncode(message));
    } catch (_) {
      // The socket is closing; the reconnect sends it again.
    }
  }

  void _sendReq(_Subscription sub) {
    _stopOlderPages(sub);
    sub
      ..initialDone = false
      ..olderPages = 0
      ..startPage();
    _send(<Object>['REQ', sub.id, for (final filter in sub.filters) filter]);
  }

  /// Asks for the stored events of [sub] up to [until] (inclusive).
  void _fetchOlder(_Subscription sub, int until) {
    sub
      ..olderUntil = until
      ..olderPages += 1
      ..startPage();
    _send(<Object>[
      'REQ',
      sub.id + olderPagesSuffix,
      for (final filter in sub.filters)
        <String, dynamic>{
          ...filter,
          'until': filter['until'] is int ? min(filter['until'] as int, until) : until,
        },
    ]);
  }

  void _stopOlderPages(_Subscription sub) {
    if (sub.olderUntil == null) return;
    sub.olderUntil = null;
    if (_status == RelayStatus.connected) _send(<Object>['CLOSE', sub.id + olderPagesSuffix]);
  }

  /// The subscription a relay message is about, and whether it is about its
  /// older pages. Null for unknown ids.
  (_Subscription, bool)? _subFor(String subId) {
    final sub = _subs[subId];
    if (sub != null) return (sub, false);
    if (!subId.endsWith(olderPagesSuffix)) return null;
    final main = _subs[subId.substring(0, subId.length - olderPagesSuffix.length)];
    if (main == null || main.olderUntil == null) return null;
    return (main, true);
  }

  void _sendEvent(_PendingPublish pending) => _send(<Object>['EVENT', pending.event.toJson()]);

  void _finish(_PendingPublish pending, PublishResult result) {
    pending.timer?.cancel();
    if (identical(_publishes[pending.event.id], pending)) _publishes.remove(pending.event.id);
    if (!pending.completer.isCompleted) pending.completer.complete(result);
  }

  // --- incoming frames ---

  void _onFrame(int id, dynamic data) {
    if (id != _connectionId) return;
    final String text;
    if (data is String) {
      if (data.length > maxFrameBytes) return;
      if (data.length * 3 > maxFrameBytes && utf8.encode(data).length > maxFrameBytes) return;
      text = data;
    } else if (data is List<int>) {
      if (data.length > maxFrameBytes) return;
      try {
        text = utf8.decode(data);
      } on FormatException {
        return;
      }
    } else {
      return;
    }
    try {
      final message = jsonDecode(text);
      if (message is! List || message.isEmpty || message[0] is! String) return;
      _handle(message);
    } catch (_) {
      // Malformed JSON or an unexpected shape: ignore the frame.
    }
  }

  void _handle(List<dynamic> message) {
    switch (message[0] as String) {
      case 'EVENT':
        _onEvent(message);
      case 'OK':
        _onOk(message);
      case 'EOSE':
        if (message.length < 2 || message[1] is! String) return;
        _onEose(message[1] as String);
      case 'CLOSED':
        _onClosed(message);
      case 'NOTICE':
        if (message.length >= 2 && message[1] is String) {
          _noticeController.add(message[1] as String);
        }
      case 'AUTH':
        if (message.length >= 2 && message[1] is String) _onAuthChallenge(message[1] as String);
    }
  }

  void _onEvent(List<dynamic> message) {
    if (message.length < 3) return;
    final subId = message[1];
    final raw = message[2];
    if (subId is! String || raw is! Map<String, dynamic>) return;
    final found = _subFor(subId);
    if (found == null) return;
    final (sub, older) = found;
    final NostrEvent event;
    try {
      event = NostrEvent.fromJson(raw);
    } on FormatException {
      return;
    }
    if (event.sig == null) return;
    if (sub.verifySignatures ? !event.verify() : !event.hasValidId()) return;
    if (older || !sub.initialDone) sub.countInPage(event.createdAt);
    sub.onEvent(event);
  }

  void _onEose(String subId) {
    final found = _subFor(subId);
    if (found == null) return;
    final (sub, older) = found;
    if (!older) {
      if (sub.initialDone) return;
      sub.initialDone = true;
      final oldest = sub.pageOldest;
      if (sub.allPages && oldest != null) {
        _fetchOlder(sub, oldest);
      } else {
        sub.onEose?.call();
      }
      return;
    }
    // A page that brought nothing older than the last one is the end.
    final until = sub.olderUntil!;
    final oldest = sub.pageOldest;
    if (oldest != null && oldest < until && sub.olderPages < maxOlderPages) {
      _fetchOlder(sub, oldest);
      return;
    }
    _stopOlderPages(sub);
    sub.onEose?.call();
  }

  void _onOk(List<dynamic> message) {
    if (message.length < 3) return;
    final eventId = message[1];
    final accepted = message[2];
    if (eventId is! String || accepted is! bool) return;
    final text = message.length > 3 && message[3] is String ? message[3] as String : '';

    if (eventId == _authEventId) {
      _onAuthResult(accepted, text);
      return;
    }
    final pending = _publishes[eventId];
    if (pending == null) return;
    if (accepted) {
      _finish(pending, PublishResult(accepted: true, message: text));
      return;
    }
    if (text.startsWith(authRequiredPrefix) && signer != null && !pending.authRetried) {
      pending.authRetried = true;
      pending.rejection = text;
      if (_authenticated) {
        _sendEvent(pending);
      } else {
        pending.waitingAuth = true;
        _authenticateIfPossible();
      }
      return;
    }
    _finish(pending, PublishResult(accepted: false, message: text));
  }

  void _onClosed(List<dynamic> message) {
    if (message.length < 2 || message[1] is! String) return;
    final found = _subFor(message[1] as String);
    if (found == null) return;
    final (sub, older) = found;
    // Older pages refused: no EOSE for this round (the caller keeps its
    // last sync point), the live subscription stays open.
    if (older) {
      sub.olderUntil = null;
      return;
    }
    final reason = message.length > 2 && message[2] is String ? message[2] as String : '';
    if (reason.startsWith(authRequiredPrefix) && signer != null && !sub.authRetried) {
      sub.authRetried = true;
      sub.closedReason = reason;
      if (_authenticated) {
        _sendReq(sub);
      } else {
        sub.waitingAuth = true;
        _authenticateIfPossible();
      }
      return;
    }
    sub.onClosed?.call(reason);
  }

  // --- NIP-42 ---

  void _onAuthChallenge(String challenge) {
    _challenge = challenge;
    _authenticated = false;
    _authEventId = null;
    if (eagerAuth || _waitingAuth) unawaited(_sendAuth());
  }

  /// A REQ or EVENT was refused with "auth-required:" and waits for AUTH.
  bool get _waitingAuth =>
      _subs.values.any((sub) => sub.waitingAuth) ||
      _publishes.values.any((pending) => pending.waitingAuth);

  /// Answers the stored challenge unless an answer is already on its way.
  /// Without a challenge yet, the relay is expected to send one.
  void _authenticateIfPossible() {
    if (_challenge != null && _authEventId == null) unawaited(_sendAuth());
  }

  Future<void> _sendAuth() async {
    final sign = signer;
    final challenge = _challenge;
    if (sign == null || challenge == null) return;
    final id = _connectionId;
    final NostrEvent event;
    try {
      event = await sign(
        kind: NostrKinds.clientAuth,
        tags: <List<String>>[
          <String>['relay', url],
          <String>['challenge', challenge],
        ],
        content: '',
        createdAt: _clock().millisecondsSinceEpoch ~/ 1000,
      );
    } catch (_) {
      return;
    }
    if (id != _connectionId || challenge != _challenge || _channel == null) return;
    _authEventId = event.id;
    _send(<Object>['AUTH', event.toJson()]);
  }

  void _onAuthResult(bool accepted, String text) {
    _authEventId = null;
    _authenticated = accepted;
    for (final sub in _subs.values.toList()) {
      if (!sub.waitingAuth) continue;
      sub.waitingAuth = false;
      if (accepted) {
        _sendReq(sub);
      } else {
        sub.onClosed?.call(sub.closedReason ?? text);
      }
    }
    for (final pending in _publishes.values.toList()) {
      if (!pending.waitingAuth) continue;
      pending.waitingAuth = false;
      if (accepted) {
        _sendEvent(pending);
      } else {
        _finish(pending, PublishResult(accepted: false, message: pending.rejection ?? text));
      }
    }
  }

  void _resetAuth() {
    _challenge = null;
    _authEventId = null;
    _authenticated = false;
  }
}

class _Subscription {
  _Subscription(
    this.id,
    this.filters,
    this.onEvent,
    this.onEose,
    this.onClosed, {
    required this.verifySignatures,
    required this.allPages,
  });

  final String id;
  RelayFilters filters;
  final void Function(NostrEvent event) onEvent;
  final void Function()? onEose;
  final void Function(String reason)? onClosed;
  final bool verifySignatures;
  final bool allPages;

  /// The EOSE of the REQ was received (later events are live ones).
  bool initialDone = false;

  /// `until` of the older page being fetched, null when none.
  int? olderUntil;
  int olderPages = 0;

  /// Oldest created_at among the stored events of the current page.
  int? pageOldest;

  void startPage() => pageOldest = null;

  void countInPage(int createdAt) {
    final oldest = pageOldest;
    if (oldest == null || createdAt < oldest) pageOldest = createdAt;
  }

  /// Already sent again once after an "auth-required:" CLOSED on this socket.
  bool authRetried = false;

  /// Closed with "auth-required:", waiting for the AUTH answer.
  bool waitingAuth = false;
  String? closedReason;
}

class _PendingPublish {
  _PendingPublish(this.event);

  final NostrEvent event;
  final Completer<PublishResult> completer = Completer<PublishResult>();
  Timer? timer;

  /// Already sent again once after an "auth-required:" OK on this socket.
  bool authRetried = false;

  /// Rejected with "auth-required:", waiting for the AUTH answer.
  bool waitingAuth = false;
  String? rejection;
}
