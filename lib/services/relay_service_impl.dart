import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/relay_models.dart';
import '../domain/services.dart';
import '../messaging/messaging_engine.dart';
import '../network/relay_transport.dart';
import '../network/socks5_client.dart';
import '../nostr/keys.dart';
import '../nostr/relay/relay_connection.dart';
import '../nostr/relay/relay_pool.dart';
import '../relays/relay_manager.dart';
import '../relays/relay_probe.dart';
import 'messaging_service_impl.dart';
import '../l10n/l10n.dart';

/// Module 5: nối [RelayManager] (relay nào), Tor (đi đường nào) với engine
/// nhắn tin, và dựng dữ liệu cho màn "Relay đang dùng".
///
/// - Mỗi engine mới hỏi [prepare]: khi người dùng chọn Tor, chờ Tor sẵn sàng
///   (thử lại mỗi [torRetryDelay] khi lỗi), không bao giờ đi thẳng thay.
/// - Khi engine kết nối ([poolStarted]): bắt đầu lịch tìm relay hằng tuần
///   bằng đúng đường đi đó, và báo tình trạng relay cho [RelayManager].
/// - Danh sách relay đổi: đổi ngay trên các kết nối đang chạy
///   (`MessagingEngine.updateRelays`), không phải kết nối lại.
/// - Module 8: người dùng thêm hay bỏ relay của mình: kết nối ngay, và gửi
///   lại danh sách hộp thư kind 10050 (relay tự thêm trước, rồi relay có
///   sẵn).
class RelayServiceImpl
    implements RelayService, EngineNetworkProvider, MessagingEngineObserver, RelayPoolClient {
  RelayServiceImpl({
    required this._manager,
    required this._tor,
    required this._settings,
    this.torRetryDelay = const Duration(seconds: 30),
    this.healthEvery = const Duration(minutes: 5),
    this._direct = const RelayTransport.direct(),
    RelayTransport Function(int socksPort)? torTransport,
    String Function(String address)? normalizeAddress,
  }) : _torTransport =
           torTransport ?? ((port) => RelayTransport.tor(Socks5Client(proxyPort: port))),
       _normalize = normalizeAddress ?? RelayManager.normalizeUserInput {
    _managerSub = _manager.changes.listen(_onDirectory);
    _updatingSub = _manager.updatingChanges.listen((_) => _refresh());
    _tor.state.addListener(_refresh);
    _settings.useTor.addListener(_refresh);
    _refresh();
  }

  /// Tor lỗi: thử khởi động lại sau chừng này.
  final Duration torRetryDelay;

  /// Đều đặn báo tình trạng relay cho [RelayManager] (để thay relay hỏng).
  final Duration healthEvery;

  final RelayManager _manager;
  final TorService _tor;
  final SettingsService _settings;
  final RelayTransport _direct;
  final RelayTransport Function(int) _torTransport;

  /// Module 8: địa chỉ người dùng gõ thành URL relay (kiểm thử dùng relay
  /// cục bộ `ws://127.0.0.1`).
  final String Function(String) _normalize;

  final ValueNotifier<RelayOverview> _overview = ValueNotifier<RelayOverview>(
    const RelayOverview(),
  );
  late final StreamSubscription<Object?> _managerSub;
  late final StreamSubscription<bool> _updatingSub;

  MessagingServiceImpl? _messaging;
  MessagingEngine? _engine;
  RelayPool? _pool;
  StreamSubscription<void>? _poolSub;
  Timer? _healthTimer;

  /// Đường đi của engine đang chạy.
  RelayTransport? _transport;

  /// Module 8: danh sách hộp thư (kind 10050) mà cờ "đã gửi" trong Isar
  /// đang nói tới: danh sách đã lưu lúc mở app, rồi danh sách gần nhất đã
  /// đưa cho engine.
  List<String>? _engineInbox;

  @override
  ValueListenable<RelayOverview> get overview => _overview;

  RelayManager get manager => _manager;

  /// Đọc danh sách relay đã lưu. Gọi một lần lúc mở app, trước khi nhắn tin.
  Future<void> load() async {
    await _manager.load();
    _engineInbox ??= _manager.inboxUrls;
  }

  /// Gắn với dịch vụ nhắn tin (gọi một lần trong `createAppServices`).
  void attach(MessagingServiceImpl messaging) {
    _messaging = messaging;
    messaging.addEngineObserver(this);
  }

  // --- EngineNetworkProvider ---

  @override
  Future<EngineNetwork?> prepare({required bool Function() cancelled}) async {
    final transport = await _waitForTransport(cancelled);
    if (transport == null || cancelled()) return null;
    _transport = transport;
    return EngineNetwork(
      relays: _manager.activeUrls,
      inboxRelays: _manager.inboxUrls,
      connector: transport.connector,
      connectTimeout: transport.connectTimeout,
    );
  }

  Future<RelayTransport?> _waitForTransport(bool Function() cancelled) async {
    while (!cancelled()) {
      if (!_settings.useTor.value) return _direct;
      try {
        final port = await _tor.start();
        if (cancelled()) return null;
        // Tắt Tor trong lúc chờ: vòng sau đi thẳng.
        if (!_settings.useTor.value) continue;
        return _torTransport(port);
      } catch (_) {
        // Chờ rồi thử lại, dừng sớm khi bị huỷ.
        final until = DateTime.now().add(torRetryDelay);
        while (!cancelled() && DateTime.now().isBefore(until)) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
      }
    }
    return null;
  }

  // --- MessagingEngineObserver ---

  @override
  void engineCreated(MessagingEngine engine, NostrKeyPair keys) {
    _engine = engine;
    engine.addPoolClient(this);
    // Module 8: relay tự thêm đã đổi lúc không có engine: gửi lại kind 10050
    // ở lần kết nối tới.
    final last = _engineInbox;
    if (last != null && !_sameList(last, _manager.inboxUrls)) _pushInbox(engine);
  }

  void _pushInbox(MessagingEngine engine) {
    final inbox = _manager.inboxUrls;
    _engineInbox = inbox;
    unawaited(engine.updateInboxRelays(inbox));
  }

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void engineDisposed(MessagingEngine engine) {
    if (identical(_engine, engine)) _engine = null;
  }

  // --- RelayPoolClient ---

  @override
  void poolStarted(RelayPool pool) {
    _stopWatching();
    _pool = pool;
    _poolSub = pool.changes.listen((_) => _onPoolChange());
    _manager.start(_transport ?? _direct);
    _healthTimer = Timer.periodic(healthEvery, (_) => _onPoolChange());
    _refresh();
  }

  @override
  void poolConnected() {}

  @override
  void poolStopped() {
    _stopWatching();
    _manager.stop();
    _refresh();
  }

  void _stopWatching() {
    unawaited(_poolSub?.cancel());
    _poolSub = null;
    _healthTimer?.cancel();
    _healthTimer = null;
    _pool = null;
  }

  void _onPoolChange() {
    final pool = _pool;
    if (pool == null) return;
    _manager.reportHealth(pool.relayInfos);
    _refresh();
  }

  void _onDirectory(Object? _) {
    final engine = _engine;
    if (engine != null && engine.isRunning) engine.updateRelays(_manager.activeUrls);
    // Module 8: relay tự thêm đổi thì danh sách hộp thư đổi theo.
    final last = _engineInbox;
    if (engine != null && last != null && !_sameList(last, _manager.inboxUrls)) {
      _pushInbox(engine);
    }
    _refresh();
  }

  // --- RelayService ---

  /// Các lần bật/tắt Tor chạy lần lượt (chạm nhanh nhiều lần vào nút gạt).
  Future<void> _torChange = Future<void>.value();

  @override
  Future<void> setUseTor(bool value) {
    final next = _torChange.then((_) => _setUseTor(value));
    _torChange = next.catchError((Object _) {});
    return next;
  }

  Future<void> _setUseTor(bool value) async {
    if (_settings.useTor.value == value) return;
    await _settings.setUseTor(value);
    final messaging = _messaging;
    final reconnect = messaging != null && messaging.isActive;
    if (reconnect) await messaging.stop();
    if (!value) await _tor.stop();
    if (reconnect) unawaited(messaging.start());
    _refresh();
  }

  @override
  Future<bool> prepareTor({Duration timeout = const Duration(seconds: 90)}) async {
    if (!_settings.useTor.value) return true;
    try {
      await _tor.start().timeout(timeout);
      return true;
    } catch (_) {
      return false;
    }
  }

  // --- Module 8: relay tự thêm ---

  /// Đường để thử relay: đường của engine đang chạy; khi chưa chạy thì đi
  /// thẳng, hoặc qua Tor khi người dùng chọn Tor (không bao giờ đi thẳng
  /// thay cho Tor).
  Future<RelayTransport> _probeTransport() async {
    final running = _transport;
    if (running != null && _pool != null) return running;
    if (!_settings.useTor.value) return _direct;
    try {
      final port = await _tor.start().timeout(const Duration(seconds: 60));
      return _torTransport(port);
    } catch (_) {
      throw RelayListException(l10n.theTorNetworkIsNotReady);
    }
  }

  @override
  Future<RelayCheck> checkRelay(String address) async {
    final url = _normalize(address);
    _manager.checkCanAdd(url);
    final transport = await _probeTransport();
    final check = await _probeCheck(url, transport);
    if (check.reachable || address.contains('://')) return check;
    // Gõ không có scheme và wss:// không được: thử ws:// (relay cục bộ,
    // relay thử nghiệm không có TLS).
    final plain = _normalize('ws://${address.trim()}');
    if (plain == url) return check;
    _manager.checkCanAdd(plain);
    final second = await _probeCheck(plain, transport);
    return second.reachable ? second : check;
  }

  Future<RelayCheck> _probeCheck(String url, RelayTransport transport) async {
    final result = await _manager.probe(url, transport);
    if (result == null) return RelayCheck(url: url, reachable: false);
    return RelayCheck(
      url: url,
      reachable: true,
      acceptsStrangers: result.accepted,
      latencyMs: result.openMs + result.readMs,
    );
  }

  /// Chỉ thêm relay đã kết nối thử thành công: dùng [check] khi đó là kết
  /// quả kết nối được của chính [address], nếu không thì thử kết nối ngay.
  /// Ném [RelayListException] ([RelayCheck.unreachableMessage]) khi không
  /// kết nối được.
  @override
  Future<void> addUserRelay(String address, {RelayCheck? check}) async {
    final url = _normalize(address);
    var tested = check != null && check.url == url && check.reachable ? check : null;
    if (tested == null) {
      _manager.checkCanAdd(url);
      tested = await _probeCheck(url, await _probeTransport());
      if (!tested.reachable) {
        throw RelayListException(RelayCheck.unreachableMessage);
      }
    }
    final measured = RelayProbeResult(
      open: Duration(milliseconds: tested.latencyMs ?? 0),
      read: Duration.zero,
      accepted: tested.acceptsStrangers,
    );
    await _manager.addUserRelay(url, measured: measured);
    // Màn hình thấy ngay; engine được báo qua [_onDirectory].
    _refresh();
  }

  @override
  Future<void> removeUserRelay(String url) async {
    await _manager.removeUserRelay(url);
    _refresh();
  }

  /// Xoá khẩn cấp: danh sách relay về ban đầu (Isar đã được xoá).
  void reset() {
    _manager.reset();
    _engineInbox = _manager.inboxUrls;
    _refresh();
  }

  Future<void> dispose() async {
    _stopWatching();
    await _managerSub.cancel();
    await _updatingSub.cancel();
    _tor.state.removeListener(_refresh);
    _settings.useTor.removeListener(_refresh);
  }

  /// 26/11/2026: last round trip to each user relay (null: no answer).
  final Map<String, int?> _pings = <String, int?>{};

  @override
  Future<void> pingUserRelays() async {
    final pool = _pool;
    if (pool == null) return;
    final users = <String>[
      for (final r in _manager.directory.active)
        if (r.origin == RelayOrigin.user) r.url,
    ];
    await Future.wait(<Future<void>>[
      for (final url in users)
        pool.ping(url).then((d) {
          _pings[url] = d?.inMilliseconds;
        }),
    ]);
    _pings.removeWhere((url, _) => !users.contains(url));
    _refresh();
  }

  void _refresh() {
    final links = <String, RelayLinkInfo>{
      for (final link in _pool?.relayInfos ?? const <RelayLinkInfo>[]) link.url: link,
    };
    final directory = _manager.directory;
    _overview.value = RelayOverview(
      relays: <RelayView>[
        for (final record in directory.active)
          RelayView(
            url: record.url,
            origin: record.origin,
            state: _stateOf(links[record.url]?.status),
            latencyMs: record.origin == RelayOrigin.user && _pings.containsKey(record.url)
                ? _pings[record.url]
                : links[record.url]?.openLatency?.inMilliseconds ?? record.openMs,
          ),
      ],
      viaTor: _settings.useTor.value,
      torState: _tor.state.value,
      lastUpdate: directory.lastUpdate,
      nextUpdate: _manager.nextUpdate,
      nostrWatchReached: directory.nostrWatchReached,
      updating: _manager.updating,
    );
  }

  static RelayLinkState _stateOf(RelayStatus? status) {
    switch (status) {
      case RelayStatus.connected:
        return RelayLinkState.connected;
      case RelayStatus.connecting:
        return RelayLinkState.connecting;
      case RelayStatus.disconnected:
      case null:
        return RelayLinkState.offline;
    }
  }
}
