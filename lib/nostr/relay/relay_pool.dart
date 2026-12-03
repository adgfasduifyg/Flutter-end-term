import 'dart:async';
import 'dart:math';

import '../../domain/chat_models.dart';
import '../crypto/hex.dart';
import '../nostr_event.dart';
import 'relay_connection.dart';

/// Result of [RelayPool.query].
class RelayQueryResult {
  const RelayQueryResult({required this.events, required this.relaysAnswered});

  /// Matching events, each id once.
  final List<NostrEvent> events;

  /// Relays that finished (EOSE or CLOSED) before the timeout.
  final int relaysAnswered;
}

/// Module 5: one of our relays as shown on the "Relay đang dùng" screen.
class RelayLinkInfo {
  const RelayLinkInfo({required this.url, required this.status, this.openLatency});

  final String url;
  final RelayStatus status;

  /// How long the last successful connection took to open, if any.
  final Duration? openLatency;
}

/// Several relays used together: our own relays (kept connected) plus
/// "extra" relays (the peer's inbox relays) opened only to publish and
/// closed again when idle.
class RelayPool {
  RelayPool({
    required Iterable<String> relays,
    this._connector,
    this._signer,
    this.idleTimeout = const Duration(seconds: 60),
    this.initialBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 60),
    this.connectTimeout = const Duration(seconds: 15),
    Random? random,
  }) : _random = random ?? Random() {
    for (final raw in relays) {
      final url = normalizeRelayUrl(raw);
      if (url == null || _relays.containsKey(url)) continue;
      _relays[url] = _newConnection(url);
    }
  }

  /// How long an extra relay stays open after its last publish finished.
  final Duration idleTimeout;
  final Duration initialBackoff;
  final Duration maxBackoff;

  /// Module 5: longest wait for a WebSocket to open (longer through Tor).
  final Duration connectTimeout;

  final RelayConnector? _connector;
  final RelaySigner? _signer;
  final Random _random;

  final Map<String, RelayConnection> _relays = <String, RelayConnection>{};
  final Map<String, _ExtraRelay> _extra = <String, _ExtraRelay>{};
  final Map<String, _PoolSubscription> _subs = <String, _PoolSubscription>{};
  final Map<String, StreamSubscription<RelayStatus>> _statusSubs =
      <String, StreamSubscription<RelayStatus>>{};
  final StreamController<ConnectionStatus> _statusController =
      StreamController<ConnectionStatus>.broadcast();
  final StreamController<void> _changes = StreamController<void>.broadcast();
  ConnectionStatus _status = ConnectionStatus.offline;
  bool _started = false;
  bool _closed = false;

  /// Our relays (normalized URLs).
  List<String> get relays => List<String>.unmodifiable(_relays.keys);

  /// Extra relays currently open (for tests).
  List<String> get openExtraRelays => List<String>.unmodifiable(_extra.keys);

  /// Connection to one of our relays, or null.
  RelayConnection? connection(String url) => _relays[normalizeRelayUrl(url) ?? url];

  /// connected if any relay is connected, connecting if any is connecting,
  /// else offline. Extra relays do not count.
  ConnectionStatus get currentStatus => _status;
  Stream<ConnectionStatus> get status => _statusController.stream;

  /// Module 5: fires when [setRelays] changed our relays or one of them
  /// changed status (for the "Relay đang dùng" screen).
  Stream<void> get changes => _changes.stream;

  /// Module 5: our relays with their status and how long their last
  /// connection took to open.
  List<RelayLinkInfo> get relayInfos => <RelayLinkInfo>[
    for (final connection in _relays.values)
      RelayLinkInfo(
        url: connection.url,
        status: connection.currentStatus,
        openLatency: connection.lastOpenLatency,
      ),
  ];

  /// Lowercase scheme and host, no default port, no trailing slash. Null
  /// when [raw] is not a ws:// or wss:// URL with a host.
  static String? normalizeRelayUrl(String raw) {
    var uri = Uri.tryParse(raw.trim());
    if (uri == null || (uri.scheme != 'wss' && uri.scheme != 'ws') || uri.host.isEmpty) {
      return null;
    }
    if (uri.userInfo.isNotEmpty || uri.hasFragment) return null;
    // Dart keeps ":443" on wss URLs; it is the same relay as without it.
    if (uri.hasPort && uri.port == (uri.scheme == 'wss' ? 443 : 80)) {
      uri = Uri(
        scheme: uri.scheme,
        host: uri.host,
        path: uri.path,
        query: uri.hasQuery ? uri.query : null,
      );
    }
    var text = uri.toString();
    while (text.endsWith('/')) {
      text = text.substring(0, text.length - 1);
    }
    return text;
  }

  /// Connects to our relays and keeps them connected.
  void start() {
    if (_started || _closed) return;
    _started = true;
    for (final connection in _relays.values) {
      _watch(connection);
      connection.connect();
    }
    _updateStatus();
  }

  /// Module 5: replaces our relays by [relays] while the pool runs (the
  /// weekly relay update). New relays are connected and get every active
  /// subscription, with the filters last given for it on any relay; removed
  /// relays are closed (their unanswered publishes fail there, and succeed
  /// on the others). Returns false when nothing changed.
  bool setRelays(Iterable<String> relays) {
    if (_closed) return false;
    final wanted = <String>[];
    for (final raw in relays) {
      final url = normalizeRelayUrl(raw);
      if (url != null && !wanted.contains(url)) wanted.add(url);
    }
    final removed = <String>[
      for (final url in _relays.keys)
        if (!wanted.contains(url)) url,
    ];
    final added = <String>[
      for (final url in wanted)
        if (!_relays.containsKey(url)) url,
    ];
    if (removed.isEmpty && added.isEmpty) return false;

    // Subscriptions still waiting for a removed relay may be done without it.
    final waitedOn = <_PoolSubscription>[
      for (final sub in _subs.values)
        if (removed.any(
          (url) => _relays[url]!.currentStatus == RelayStatus.connected && !sub.done.contains(url),
        ))
          sub,
    ];
    for (final url in removed) {
      final connection = _relays.remove(url)!;
      unawaited(_statusSubs.remove(url)?.cancel());
      for (final sub in _subs.values) {
        sub.forget(url);
      }
      unawaited(connection.close());
    }
    for (final url in added) {
      final connection = _relays[url] = _newConnection(url);
      for (final sub in _subs.values) {
        _subscribeOn(sub, url, connection);
      }
      if (_started) {
        _watch(connection);
        connection.connect();
      }
    }
    for (final sub in waitedOn) {
      if (identical(_subs[sub.id], sub) && _allDone(sub)) sub.onAllDone?.call();
    }
    _updateStatus();
    _notifyChange();
    return true;
  }

  /// Closes every connection. The pool cannot be started again.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final sub in _statusSubs.values) {
      await sub.cancel();
    }
    _statusSubs.clear();
    for (final sub in _subs.values) {
      sub.cancelTimers();
    }
    _subs.clear();
    final closing = <Future<void>>[
      for (final connection in _relays.values) connection.close(),
      for (final extra in _extra.values) extra.connection.close(),
    ];
    for (final extra in _extra.values) {
      extra.idleTimer?.cancel();
    }
    _extra.clear();
    await Future.wait(closing);
    _setStatus(ConnectionStatus.offline);
    await _statusController.close();
    await _changes.close();
  }

  /// Publishes [event] to our relays plus [extraRelays]. Completes with true
  /// as soon as one relay accepted it, false if none did before [timeout]
  /// (or all of them refused). The other relays keep trying in the
  /// background until their own answer or the timeout.
  Future<bool> publish(
    NostrEvent event, {
    Iterable<String> extraRelays = const <String>[],
    Duration timeout = const Duration(seconds: 30),
  }) {
    if (_closed) return Future<bool>.value(false);
    final futures = <Future<PublishResult>>[
      for (final connection in _relays.values) connection.publish(event, timeout: timeout),
    ];
    final extras = <String>{};
    for (final raw in extraRelays) {
      final url = normalizeRelayUrl(raw);
      if (url == null || _relays.containsKey(url) || !extras.add(url)) continue;
      final extra = _acquireExtra(url);
      futures.add(
        extra.connection.publish(event, timeout: timeout).whenComplete(() => _releaseExtra(url)),
      );
    }
    if (futures.isEmpty) return Future<bool>.value(false);

    final completer = Completer<bool>();
    var remaining = futures.length;
    for (final future in futures) {
      unawaited(
        future.then(
          (result) {
            remaining--;
            if (completer.isCompleted) return;
            if (result.accepted) {
              completer.complete(true);
            } else if (remaining == 0) {
              completer.complete(false);
            }
          },
          onError: (Object _) {
            remaining--;
            if (!completer.isCompleted && remaining == 0) completer.complete(false);
          },
        ),
      );
    }
    return completer.future;
  }

  /// Subscribes on all our relays. [onEvent] gets each event with the relay
  /// it came from (the same event may come from several relays). [onEose]
  /// runs on each relay's EOSE (again after each reconnect). [onAllDone]
  /// runs each time every connected relay has sent EOSE or CLOSED for this
  /// subscription, or has sent nothing for [eoseTimeout] (so one silent
  /// relay does not block the others; a relay still sending its stored
  /// events is waited for), and at least one of them sent EOSE.
  /// With [verifySignatures] false only event ids are checked, and with
  /// [allPages] older stored events are fetched page by page (see
  /// [RelayConnection.subscribe]). Returns the subscription id.
  String subscribe(
    RelayFilters filters, {
    required void Function(NostrEvent event, String relayUrl) onEvent,
    void Function(String relayUrl)? onEose,
    void Function()? onAllDone,
    Duration eoseTimeout = const Duration(seconds: 10),
    bool verifySignatures = true,
    bool allPages = false,
  }) {
    final subId = _newSubId();
    final sub = _PoolSubscription(
      subId,
      filters,
      onEvent: onEvent,
      onEose: onEose,
      onAllDone: onAllDone,
      eoseTimeout: eoseTimeout,
      verifySignatures: verifySignatures,
      allPages: allPages,
    );
    _subs[subId] = sub;
    for (final entry in _relays.entries) {
      _subscribeOn(sub, entry.key, entry.value);
    }
    return subId;
  }

  /// Sends [sub] on one of our relays.
  void _subscribeOn(_PoolSubscription sub, String url, RelayConnection connection) {
    connection.subscribe(
      sub.id,
      sub.latestFilters,
      verifySignatures: sub.verifySignatures,
      allPages: sub.allPages,
      onEvent: (event) {
        if (sub.eoseTimers.containsKey(url)) sub.active.add(url);
        sub.onEvent(event, url);
      },
      onEose: () {
        sub.onEose?.call(url);
        _relayDone(sub, url, eose: true);
      },
      onClosed: (_) => _relayDone(sub, url),
    );
    if (connection.currentStatus == RelayStatus.connected) _startEoseTimer(sub, url);
  }

  /// 28/11/2026: new filters for [subId], asked again from every relay now
  /// ([RelayConnection.resubscribe]).
  void resubscribe(String subId, RelayFilters filters) {
    _subs[subId]?.latestFilters = filters;
    for (final relay in _relays.values) {
      relay.resubscribe(subId, filters);
    }
  }

  /// Changes the filters used when [subId] is sent again after a reconnect,
  /// on every relay or only on [relayUrl].
  void updateFilters(String subId, RelayFilters filters, {String? relayUrl}) {
    // Module 5: a relay added later starts from the newest filters.
    _subs[subId]?.latestFilters = filters;
    for (final entry in _relays.entries) {
      if (relayUrl != null && entry.key != relayUrl) continue;
      entry.value.updateFilters(subId, filters);
    }
  }

  void unsubscribe(String subId) {
    _subs.remove(subId)?.cancelTimers();
    for (final connection in _relays.values) {
      connection.unsubscribe(subId);
    }
  }

  /// One-shot query on our relays: collects events until every relay that is
  /// not disconnected has answered EOSE (or CLOSED), or until [timeout].
  /// Module 5: with [verifySignatures] false only event ids are checked (for
  /// many events that are only hints, like NIP-66 relay reports).
  /// 26/11/2026: round trip to relay [url] on its open connection: a REQ
  /// for an id that cannot exist, timed until the EOSE (or CLOSED). Null
  /// when the relay is not connected or does not answer within [timeout].
  /// Nothing is published and the relay learns nothing new.
  Future<Duration?> ping(String url, {Duration timeout = const Duration(seconds: 5)}) async {
    final key = normalizeRelayUrl(url) ?? url;
    final connection = _relays[key];
    if (connection == null || connection.currentStatus != RelayStatus.connected) return null;
    final subId = _newSubId();
    final done = Completer<Duration?>();
    final clock = Stopwatch()..start();
    void finish() {
      if (!done.isCompleted) done.complete(clock.elapsed);
    }

    final random = Random.secure();
    final id = List<String>.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    connection.subscribe(
      subId,
      <Map<String, dynamic>>[
        <String, dynamic>{
          'ids': <String>[id],
          'limit': 1,
        },
      ],
      onEvent: (_) {},
      onEose: finish,
      onClosed: (_) => finish(),
    );
    try {
      return await done.future.timeout(timeout, onTimeout: () => null);
    } finally {
      connection.unsubscribe(subId);
    }
  }

  Future<RelayQueryResult> query(
    RelayFilters filters, {
    Duration timeout = const Duration(seconds: 4),
    bool verifySignatures = true,
  }) {
    if (_closed || _relays.isEmpty) {
      return Future<RelayQueryResult>.value(
        const RelayQueryResult(events: <NostrEvent>[], relaysAnswered: 0),
      );
    }
    final subId = _newSubId();
    final events = <String, NostrEvent>{};
    final waiting = <String>{};
    var answered = 0;
    final completer = Completer<RelayQueryResult>();
    final statusSubs = <StreamSubscription<RelayStatus>>[];
    Timer? timer;

    void finish() {
      if (completer.isCompleted) return;
      timer?.cancel();
      for (final sub in statusSubs) {
        unawaited(sub.cancel());
      }
      for (final connection in _relays.values) {
        connection.unsubscribe(subId);
      }
      completer.complete(
        RelayQueryResult(events: events.values.toList(), relaysAnswered: answered),
      );
    }

    void relayDone(String url, {required bool answeredQuery}) {
      if (!waiting.remove(url)) return;
      if (answeredQuery) answered++;
      if (waiting.isEmpty) finish();
    }

    for (final entry in _relays.entries) {
      final url = entry.key;
      final connection = entry.value;
      if (connection.currentStatus == RelayStatus.disconnected) continue;
      waiting.add(url);
      statusSubs.add(
        connection.status.listen((status) {
          if (status == RelayStatus.disconnected) relayDone(url, answeredQuery: false);
        }),
      );
      connection.subscribe(
        subId,
        filters,
        verifySignatures: verifySignatures,
        onEvent: (event) => events[event.id] = event,
        onEose: () => relayDone(url, answeredQuery: true),
        onClosed: (_) => relayDone(url, answeredQuery: true),
      );
    }
    if (waiting.isEmpty) {
      finish();
    } else {
      timer = Timer(timeout, finish);
    }
    return completer.future;
  }

  // --- internals ---

  /// Extra relays only answer AUTH when they insist (a REQ or EVENT refused
  /// with "auth-required:"): signing a challenge right before publishing a
  /// gift wrap would tell the peer's relay who sent it.
  RelayConnection _newConnection(String url, {bool eagerAuth = true}) => RelayConnection(
    url,
    connector: _connector,
    signer: _signer,
    eagerAuth: eagerAuth,
    initialBackoff: initialBackoff,
    maxBackoff: maxBackoff,
    connectTimeout: connectTimeout,
    random: _random,
  );

  void _watch(RelayConnection connection) {
    _statusSubs[connection.url] = connection.status.listen((_) {
      // Ignore a relay removed by setRelays (its close() reports it).
      if (identical(_relays[connection.url], connection)) _onRelayStatus(connection);
    });
  }

  void _notifyChange() {
    if (!_changes.isClosed) _changes.add(null);
  }

  String _newSubId() {
    final bytes = List<int>.generate(8, (_) => _random.nextInt(256));
    return Hex.encode(bytes);
  }

  /// [url] finished (EOSE, CLOSED or silent for too long) for [sub].
  void _relayDone(_PoolSubscription sub, String url, {bool eose = false}) {
    if (!identical(_subs[sub.id], sub)) return;
    sub.eoseTimers.remove(url)?.cancel();
    sub.done.add(url);
    if (eose) sub.eosed.add(url);
    if (_allDone(sub)) sub.onAllDone?.call();
  }

  void _startEoseTimer(_PoolSubscription sub, String url) {
    sub.eoseTimers.remove(url)?.cancel();
    sub.active.remove(url);
    sub.eoseTimers[url] = Timer(sub.eoseTimeout, () {
      sub.eoseTimers.remove(url);
      if (sub.done.contains(url)) return;
      // Still sending stored events (a slow link): wait again.
      if (sub.active.contains(url)) {
        _startEoseTimer(sub, url);
      } else {
        _relayDone(sub, url);
      }
    });
  }

  /// Every connected relay is done and at least one of them sent EOSE:
  /// relays that only timed out have delivered nothing.
  bool _allDone(_PoolSubscription sub) {
    var anyEose = false;
    for (final entry in _relays.entries) {
      if (entry.value.currentStatus != RelayStatus.connected) continue;
      if (!sub.done.contains(entry.key)) return false;
      if (sub.eosed.contains(entry.key)) anyEose = true;
    }
    return anyEose;
  }

  _ExtraRelay _acquireExtra(String url) {
    final extra = _extra.putIfAbsent(url, () => _ExtraRelay(_newConnection(url, eagerAuth: false)));
    extra.idleTimer?.cancel();
    extra.idleTimer = null;
    extra.users++;
    extra.connection.connect();
    return extra;
  }

  void _releaseExtra(String url) {
    final extra = _extra[url];
    if (extra == null) return;
    extra.users--;
    if (extra.users > 0) return;
    extra.idleTimer?.cancel();
    extra.idleTimer = Timer(idleTimeout, () {
      if (extra.users > 0 || !identical(_extra[url], extra)) return;
      _extra.remove(url);
      unawaited(extra.connection.close());
    });
  }

  void _onRelayStatus(RelayConnection connection) {
    final url = connection.url;
    final connected = connection.currentStatus == RelayStatus.connected;
    for (final sub in _subs.values) {
      if (connected) {
        if (!sub.done.contains(url) && !sub.eoseTimers.containsKey(url)) {
          _startEoseTimer(sub, url);
        }
      } else {
        // A new EOSE is expected after the reconnect.
        sub.done.remove(url);
        sub.eosed.remove(url);
        sub.active.remove(url);
        sub.eoseTimers.remove(url)?.cancel();
      }
    }
    _updateStatus();
    _notifyChange();
  }

  void _updateStatus() {
    var status = ConnectionStatus.offline;
    for (final connection in _relays.values) {
      if (connection.currentStatus == RelayStatus.connected) {
        status = ConnectionStatus.connected;
        break;
      }
      if (connection.currentStatus == RelayStatus.connecting) status = ConnectionStatus.connecting;
    }
    _setStatus(status);
  }

  void _setStatus(ConnectionStatus status) {
    if (_status == status) return;
    _status = status;
    if (!_statusController.isClosed) _statusController.add(status);
  }
}

class _PoolSubscription {
  _PoolSubscription(
    this.id,
    this.latestFilters, {
    required this.onEvent,
    required this.onEose,
    required this.onAllDone,
    required this.eoseTimeout,
    required this.verifySignatures,
    required this.allPages,
  });

  final String id;

  /// Filters last given for this subscription (on any relay).
  RelayFilters latestFilters;
  final void Function(NostrEvent event, String relayUrl) onEvent;
  final void Function(String relayUrl)? onEose;
  final void Function()? onAllDone;
  final Duration eoseTimeout;
  final bool verifySignatures;
  final bool allPages;

  /// Relays that sent EOSE or CLOSED (or stayed silent too long) since
  /// their last (re)connect.
  final Set<String> done = <String>{};

  /// Relays of [done] that sent EOSE.
  final Set<String> eosed = <String>{};

  /// Per connected relay that has not answered yet.
  final Map<String, Timer> eoseTimers = <String, Timer>{};

  /// Relays that sent an event since their timer started.
  final Set<String> active = <String>{};

  /// [url] is no longer one of our relays.
  void forget(String url) {
    done.remove(url);
    eosed.remove(url);
    active.remove(url);
    eoseTimers.remove(url)?.cancel();
  }

  void cancelTimers() {
    for (final timer in eoseTimers.values) {
      timer.cancel();
    }
    eoseTimers.clear();
    active.clear();
  }
}

class _ExtraRelay {
  _ExtraRelay(this.connection);

  final RelayConnection connection;
  int users = 0;
  Timer? idleTimer;
}
