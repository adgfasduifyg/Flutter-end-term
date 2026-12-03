import 'dart:async';
import 'dart:math';

import '../domain/relay_models.dart';
import '../messaging/relay_defaults.dart';
import '../network/relay_transport.dart';
import '../nostr/relay/relay_connection.dart';
import '../nostr/relay/relay_pool.dart';
import 'nostr_watch.dart';
import 'relay_directory.dart';
import 'relay_probe.dart';
import '../l10n/l10n.dart';

/// Module 5: nơi lưu [RelayDirectory] (Isar, `SettingsRepository`).
abstract class RelayDirectoryStore {
  Future<String?> loadRelayDirectory();
  Future<void> saveRelayDirectory(String encoded);
}

/// Module 5: chọn relay cho Haha. Module 8: người dùng tự thêm được tối đa
/// [RelayLimits.maxUserRelays] relay ([addUserRelay], [removeUserRelay]);
/// relay có sẵn và relay tự tìm thì người dùng không sửa được.
///
/// - Relay tự thêm luôn được dùng, đứng sau relay có sẵn, không bị đo lại,
///   thay hay bỏ, và chiếm chỗ của relay tự tìm (tổng vẫn tối đa
///   [maxRelays]).
/// - Luôn dùng 5 relay có sẵn ([RelayDefaults.relays]), là chỗ gặp chung
///   của mọi người dùng Haha (danh sách kind 10050 ghi các relay này, sau
///   relay tự thêm), nên tin nhắn giữa hai người dùng Haha không phụ thuộc
///   vào relay mỗi người tìm được. Relay tự tìm không vào kind 10050.
/// - Mỗi tuần một lần (lần đầu ngay sau khi cài), tìm thêm relay từ dữ liệu
///   đo của nostr.watch ([NostrWatchSource]) rồi tự đo từ điện thoại
///   ([RelayProbe]). Chỉ thêm relay đạt yêu cầu "dưới 1000 ms":
///   - kết nối thẳng: mở kết nối và một lượt hỏi-đáp đo từ điện thoại đều
///     dưới [maxLatency], và số đo của nostr.watch cũng dưới mức đó;
///   - qua Tor: Tor luôn thêm vài trăm ms đến vài giây, nên dùng số đo của
///     nostr.watch (dưới [maxLatency]) và chỉ cần relay trả lời được qua
///     Tor.
/// - Tổng cộng ít nhất [RelayDefaults.relays] (5) và nhiều nhất [maxRelays]
///   (20) relay. Relay tìm được tuần trước mà vẫn đạt thì được giữ, để danh
///   sách ít thay đổi.
/// - Relay tìm được mà mất kết nối quá [replaceAfter] (trong khi các relay
///   khác vẫn kết nối, tức là mạng vẫn tốt) được thay bằng relay dự bị. Khi
///   số relay kết nối được ít hơn [minConnected] quá lâu mà hết relay dự bị,
///   Haha tìm lại sớm (cách lần thử trước ít nhất [retryAfterFailure]).
/// - nostr.watch không trả lời: đo các relay dự phòng có sẵn
///   ([RelayDefaults.backupRelays]) và thử lại nostr.watch sau 1 ngày.
class RelayManager {
  RelayManager({
    required this._store,
    List<String> builtIn = RelayDefaults.relays,
    List<String> backup = RelayDefaults.backupRelays,
    NostrWatchSource? source,
    RelayProbe Function(RelayConnector connector, Duration timeout)? probeFactory,
    DateTime Function()? clock,
    this.maxRelays = RelayLimits.maxRelays,
    this.maxUserRelays = RelayLimits.maxUserRelays,
    this.minConnected = 5,
    this.maxLatency = const Duration(milliseconds: 1000),
    this.updateEvery = const Duration(days: 7),
    this.retryNostrWatchAfter = const Duration(days: 1),
    this.retryAfterFailure = const Duration(hours: 6),
    this.replaceAfter = const Duration(minutes: 30),
    this.checkEvery = const Duration(minutes: 5),
    this.firstCheckDelay = const Duration(seconds: 20),
    this.maxSpares = 10,
  }) : _builtIn = <String>[for (final url in builtIn) ?RelayPool.normalizeRelayUrl(url)],
       _backup = <String>[for (final url in backup) ?RelayPool.normalizeRelayUrl(url)],
       _source = source ?? NostrWatchSource(),
       _probeFactory =
           probeFactory ??
           ((connector, timeout) => RelayProbe(connector: connector, timeout: timeout)),
       _clock = clock ?? DateTime.now {
    _directory = RelayDirectory.initial(_builtIn);
  }

  final int maxRelays;
  final int maxUserRelays;
  final int minConnected;
  final Duration maxLatency;
  final Duration updateEvery;

  /// Lần trước không lấy được dữ liệu nostr.watch: tìm lại sau chừng này.
  final Duration retryNostrWatchAfter;

  /// Lần thử trước bị lỗi hoặc bị ngắt: không thử lại trước chừng này.
  final Duration retryAfterFailure;
  final Duration replaceAfter;
  final Duration checkEvery;
  final Duration firstCheckDelay;
  final int maxSpares;

  /// Đo nhiều nhất chừng này relay của nostr.watch mỗi lần (qua Tor ít hơn).
  /// Đo thật trên máy chị ngày 30/10/2026: khoảng một nửa relay nhanh nhất
  /// không nhận sự kiện của người lạ, nên phải đo nhiều để còn relay dự bị.
  static const int probeLimitDirect = 100;
  static const int probeLimitTor = 40;

  final RelayDirectoryStore _store;
  final List<String> _builtIn;
  final List<String> _backup;
  final NostrWatchSource _source;
  final RelayProbe Function(RelayConnector, Duration) _probeFactory;
  final DateTime Function() _clock;

  late RelayDirectory _directory;
  final StreamController<RelayDirectory> _changes = StreamController<RelayDirectory>.broadcast();
  final StreamController<bool> _updatingChanges = StreamController<bool>.broadcast();

  RelayTransport? _transport;
  Timer? _timer;
  Timer? _firstCheck;
  Future<bool>? _running;
  bool _updating = false;

  /// Tăng khi [stop] hay [reset]: lần tìm đang chạy bỏ kết quả.
  int _generation = 0;

  /// Relay tìm được đang mất kết nối: từ lúc nào.
  final Map<String, DateTime> _offlineSince = <String, DateTime>{};

  /// Số relay kết nối được ít hơn [minConnected] từ lúc nào.
  DateTime? _fewSince;

  RelayDirectory get directory => _directory;
  List<String> get activeUrls => _directory.activeUrls;
  List<String> get builtIn => List<String>.unmodifiable(_builtIn);

  /// Module 8: relay người dùng tự thêm.
  List<String> get userUrls => _directory.userUrls;

  /// Danh sách hộp thư (kind 10050): relay tự thêm trước (người dùng chọn
  /// để nhận tin ở đó), rồi relay có sẵn (chỗ gặp chung của Haha).
  List<String> get inboxUrls => <String>[...userUrls, ..._builtIn];
  Stream<RelayDirectory> get changes => _changes.stream;
  bool get updating => _updating;
  Stream<bool> get updatingChanges => _updatingChanges.stream;

  /// Lần tìm tiếp theo.
  DateTime? get nextUpdate {
    final last = _directory.lastUpdate;
    if (last == null) return null;
    return last.add(_directory.nostrWatchReached ? updateEvery : retryNostrWatchAfter);
  }

  /// Đọc danh sách đã lưu (gọi một lần khi mở app).
  Future<void> load() async {
    String? saved;
    try {
      saved = await _store.loadRelayDirectory();
    } catch (_) {
      saved = null;
    }
    _directory = RelayDirectory.decode(
      saved,
      _builtIn,
      maxActive: maxRelays,
      maxUser: maxUserRelays,
    );
    _emit();
  }

  /// Bắt đầu theo dõi lịch tìm relay, đi bằng [transport] (thẳng hay Tor).
  void start(RelayTransport transport) {
    stop();
    _transport = transport;
    final generation = _generation;
    _firstCheck = Timer(firstCheckDelay, () {
      if (generation == _generation) unawaited(_checkDue());
    });
    _timer = Timer.periodic(checkEvery, (_) {
      if (generation == _generation) unawaited(_checkDue());
    });
  }

  /// Dừng lịch; lần tìm đang chạy bỏ kết quả.
  void stop() {
    _generation++;
    _timer?.cancel();
    _firstCheck?.cancel();
    _timer = null;
    _firstCheck = null;
    _transport = null;
    _offlineSince.clear();
    _fewSince = null;
    _setUpdating(false);
  }

  /// Xoá khẩn cấp: về danh sách ban đầu (Isar đã được xoá, không ghi gì).
  void reset() {
    stop();
    _directory = RelayDirectory.initial(_builtIn);
    _emit();
  }

  Future<void> dispose() async {
    stop();
    await _changes.close();
    await _updatingChanges.close();
  }

  // --- Module 8: relay tự thêm ---

  /// Chuẩn hoá địa chỉ người dùng gõ. Nhận mọi dạng địa chỉ relay:
  /// `wss://` và `ws://` (cả relay cục bộ như `ws://10.0.2.2:7000`), tên máy
  /// không có dấu chấm (`localhost`), địa chỉ IP, cổng; `https://` thành
  /// `wss://`, `http://` thành `ws://`; thiếu scheme thì thêm `wss://`
  /// (khi không kết nối được, `RelayServiceImpl.checkRelay` thử thêm `ws://`).
  /// Bỏ phần `#...`. Ném [RelayListException] khi trống, quá dài, scheme lạ
  /// hoặc có tên đăng nhập. Relay chỉ được thêm sau khi kết nối thử thành
  /// công (xem `RelayServiceImpl.addUserRelay`).
  static String normalizeUserInput(String input) {
    var text = input.trim();
    if (text.isEmpty) throw RelayListException(l10n.enterARelayAddress);
    if (text.length > RelayLimits.maxUrlLength) {
      throw RelayListException(l10n.theRelayAddressIsTooLong);
    }
    if (!text.contains('://')) text = 'wss://$text';
    final cut = text.indexOf('://');
    final scheme = switch (text.substring(0, cut).toLowerCase()) {
      'wss' || 'https' => 'wss',
      'ws' || 'http' => 'ws',
      _ => null,
    };
    if (scheme == null) {
      throw RelayListException(l10n.theRelayAddressMustStartWith);
    }
    var rest = text.substring(cut + 3);
    final hash = rest.indexOf('#');
    if (hash >= 0) rest = rest.substring(0, hash);
    final url = RelayPool.normalizeRelayUrl('$scheme://$rest');
    final host = url == null ? '' : Uri.parse(url).host;
    if (url == null || host.isEmpty || host.contains(' ')) {
      throw RelayListException(l10n.invalidRelayAddressExampleWssRelay);
    }
    return url;
  }

  /// Kiểm tra trước khi thêm: [url] (đã chuẩn hoá) đã có trong danh sách
  /// chưa, danh sách đầy chưa. Ném [RelayListException].
  void checkCanAdd(String url) {
    if (_builtIn.contains(url)) {
      throw RelayListException(l10n.thisRelayIsAlreadyBuiltInto);
    }
    if (userUrls.contains(url)) throw RelayListException(l10n.youAlreadyAddedThisRelay);
    if (userUrls.length >= maxUserRelays) {
      throw RelayListException(l10n.youCanAddAtMostRelays(maxUserRelays));
    }
  }

  /// Đo [url] bằng [transport] (thẳng hay Tor) như khi tìm relay.
  Future<RelayProbeResult?> probe(String url, RelayTransport transport) =>
      _probeFactory(transport.connector, transport.probeTimeout).measure(url);

  /// Thêm relay [url] (đã chuẩn hoá) vào cuối nhóm relay tự thêm. Relay tự
  /// tìm cuối cùng nhường chỗ (thành relay dự bị) khi đã đủ [maxRelays].
  Future<void> addUserRelay(String url, {RelayProbeResult? measured}) async {
    checkCanAdd(url);
    final found = <RelayRecord>[
      for (final r in _directory.active)
        if (RelayDirectory.isFound(r) && r.url != url) r,
    ];
    final users = <RelayRecord>[
      for (final r in _directory.active)
        if (r.origin == RelayOrigin.user) r,
      RelayRecord(
        url: url,
        origin: RelayOrigin.user,
        openMs: measured?.openMs,
        readMs: measured?.readMs,
      ),
    ];
    final room = maxRelays - _builtIn.length - users.length;
    final kept = found.take(room < 0 ? 0 : room).toList();
    final dropped = found.skip(kept.length).toList();
    _directory = _directory.copyWith(
      active: <RelayRecord>[..._builtInRecords(), ...users, ...kept],
      spares: <RelayRecord>[
        ...dropped,
        ..._directory.spares.where((r) => r.url != url),
      ].take(maxSpares).toList(),
    );
    _offlineSince.remove(url);
    await _save(_generation);
    _emit();
  }

  /// Bỏ relay tự thêm [url]. Một relay dự bị (nếu có) lấp chỗ trống.
  Future<void> removeUserRelay(String url) async {
    if (!userUrls.contains(url)) return;
    var active = <RelayRecord>[
      for (final r in _directory.active)
        if (r.url != url) r,
    ];
    var spares = List<RelayRecord>.of(_directory.spares);
    if (spares.isNotEmpty && active.length < maxRelays) {
      active = <RelayRecord>[...active, spares.first];
      spares = spares.sublist(1);
    }
    _directory = _directory.copyWith(active: active, spares: spares);
    await _save(_generation);
    _emit();
  }

  List<RelayRecord> _builtInRecords() => <RelayRecord>[
    for (final r in _directory.active)
      if (r.origin == RelayOrigin.builtIn) r,
  ];

  /// Đến lịch thì tìm relay.
  Future<void> _checkDue() async {
    if (_isDue()) await update();
  }

  bool _isDue() {
    final now = _clock();
    final attempt = _directory.lastAttempt;
    final last = _directory.lastUpdate;
    // Lần thử gần nhất chưa xong (lỗi, app bị tắt): chờ trước khi thử lại.
    if (attempt != null &&
        (last == null || attempt.isAfter(last)) &&
        now.difference(attempt) < retryAfterFailure) {
      return false;
    }
    final next = nextUpdate;
    return next == null || !now.isBefore(next);
  }

  /// Tìm và đo relay ngay (theo lịch, hoặc khi thiếu relay). Trả về true
  /// khi danh sách đã được cập nhật. Chỉ một lần tìm chạy một lúc.
  Future<bool> update() => _running ??= _update().whenComplete(() => _running = null);

  Future<bool> _update() async {
    final transport = _transport;
    if (transport == null) return false;
    final generation = _generation;
    final started = _clock();
    _directory = _directory.copyWith(lastAttempt: started);
    await _save(generation);
    _setUpdating(true);
    try {
      // 1. Dữ liệu của nostr.watch.
      List<RelayCandidate>? watched;
      try {
        watched = await _source.fetch(
          connector: transport.connector,
          connectTimeout: transport.connectTimeout,
          now: started,
        );
      } catch (_) {
        watched = null;
      }
      if (generation != _generation) return false;

      // Relay có sẵn và relay tự thêm: không đo, không thay (module 8).
      final users = <RelayRecord>[
        for (final r in _directory.active)
          if (r.origin == RelayOrigin.user) r,
      ];
      final builtIn = <String>{..._builtIn, for (final r in users) r.url};
      final limit = maxLatency.inMilliseconds;
      final monitorMs = <String, int>{};
      final toProbe = <String>[];
      void consider(String url) {
        if (!builtIn.contains(url) && !toProbe.contains(url)) toProbe.add(url);
      }

      // Relay đang dùng và dự bị: đo lại, giữ nếu vẫn đạt.
      for (final record in <RelayRecord>[..._directory.active, ..._directory.spares]) {
        if (!RelayDirectory.isFound(record) || builtIn.contains(record.url)) continue;
        if (record.monitorMs != null) monitorMs[record.url] = record.monitorMs!;
        consider(record.url);
      }
      final probeLimit = transport.viaTor ? probeLimitTor : probeLimitDirect;
      var fromWatch = 0;
      for (final c in watched ?? const <RelayCandidate>[]) {
        if (c.rttOpenMs >= limit || (c.rttReadMs != null && c.rttReadMs! >= limit)) continue;
        if (builtIn.contains(c.url)) continue;
        monitorMs[c.url] = c.rttOpenMs;
        if (toProbe.contains(c.url)) continue;
        if (fromWatch >= probeLimit) continue;
        toProbe.add(c.url);
        fromWatch++;
      }
      final wanted = max(0, maxRelays - _builtIn.length - users.length);
      if (watched == null || fromWatch < wanted) {
        for (final url in _backup) {
          consider(url);
        }
      }

      // 2. Tự đo từ điện thoại.
      final probe = _probeFactory(transport.connector, transport.probeTimeout);
      final measured = await probe.measureAll(
        toProbe,
        parallel: transport.viaTor ? 4 : 8,
        cancelled: () => generation != _generation,
      );
      if (generation != _generation) return false;

      // 3. Chọn.
      final watchedUrls = <String>{for (final c in watched ?? const <RelayCandidate>[]) c.url};
      final qualified = <RelayRecord>[];
      for (final url in toProbe) {
        final result = measured[url];
        // Không trả lời, hoặc không nhận sự kiện của người lạ (relay riêng,
        // trả phí, đòi đăng nhập): không dùng để nhắn tin được.
        if (result == null || !result.accepted) continue;
        final monitor = monitorMs[url];
        final ok = transport.viaTor
            // Qua Tor: số đo của nostr.watch dưới mức, và trả lời được qua Tor.
            ? (monitor == null || monitor < limit)
            : result.openMs < limit &&
                  result.readMs < limit &&
                  (monitor == null || monitor < limit);
        if (!ok) continue;
        final previous = _originOf(url);
        qualified.add(
          RelayRecord(
            url: url,
            origin: watchedUrls.contains(url)
                ? RelayOrigin.nostrWatch
                : previous ?? (_backup.contains(url) ? RelayOrigin.backup : RelayOrigin.nostrWatch),
            openMs: result.openMs,
            readMs: result.readMs,
            monitorMs: monitor,
          ),
        );
      }
      int score(RelayRecord r) =>
          transport.viaTor ? (r.monitorMs ?? limit) + r.readMs! : r.openMs! + r.readMs!;
      final kept = <RelayRecord>[
        for (final old in _directory.active)
          if (RelayDirectory.isFound(old)) ...qualified.where((q) => q.url == old.url),
      ];
      final fresh = qualified.where((q) => !kept.any((k) => k.url == q.url)).toList()
        ..sort((a, b) => score(a).compareTo(score(b)));
      final chosen = <RelayRecord>[...kept, ...fresh].take(wanted).toList();

      // Người dùng có thể đã thêm hay bỏ relay trong lúc đo: lấy danh sách
      // relay tự thêm mới nhất.
      final usersNow = <RelayRecord>[
        for (final r in _directory.active)
          if (r.origin == RelayOrigin.user) r,
      ];
      bool isUser(RelayRecord r) => usersNow.any((u) => u.url == r.url);
      final room = max(0, maxRelays - _builtIn.length - usersNow.length);
      final usable = chosen.where((r) => !isUser(r)).toList();
      final picked = usable.take(room).toList();
      final spares = <RelayRecord>[
        ...usable.skip(picked.length),
        ...fresh.where((q) => !chosen.contains(q) && !isUser(q)),
      ].take(maxSpares).toList();
      _directory = RelayDirectory(
        active: <RelayRecord>[
          for (final url in _builtIn)
            _recordOf(url) ?? RelayRecord(url: url, origin: RelayOrigin.builtIn),
          ...usersNow,
          ...picked,
        ],
        spares: spares,
        lastUpdate: _clock(),
        lastAttempt: started,
        nostrWatchReached: watched != null,
      );
      _offlineSince.clear();
      _fewSince = null;
      await _save(generation);
      _emit();
      return true;
    } finally {
      if (generation == _generation) _setUpdating(false);
    }
  }

  /// Gọi mỗi khi trạng thái các relay đang dùng thay đổi (và đều đặn): thay
  /// relay tìm được đã hỏng, thêm relay dự bị khi kết nối được quá ít.
  void reportHealth(List<RelayLinkInfo> links) {
    if (_transport == null) return;
    final now = _clock();
    final connected = links.where((l) => l.status == RelayStatus.connected).length;
    // Không relay nào kết nối: mạng hỏng hoặc Tor chưa sẵn sàng, không đổi gì.
    if (connected == 0) {
      _offlineSince.clear();
      _fewSince = null;
      return;
    }
    // Chỉ relay tự tìm được thay; relay có sẵn và relay tự thêm thì không.
    final found = <String>{
      for (final r in _directory.active)
        if (RelayDirectory.isFound(r)) r.url,
    };
    for (final link in links) {
      if (!found.contains(link.url)) continue;
      if (link.status == RelayStatus.connected) {
        _offlineSince.remove(link.url);
      } else {
        _offlineSince.putIfAbsent(link.url, () => now);
      }
    }
    _offlineSince.removeWhere((url, _) => !found.contains(url));

    final broken = <String>{
      for (final entry in _offlineSince.entries)
        if (now.difference(entry.value) >= replaceAfter) entry.key,
    };
    var active = <RelayRecord>[
      for (final r in _directory.active)
        if (!broken.contains(r.url)) r,
    ];
    var spares = List<RelayRecord>.of(_directory.spares);
    var changed = broken.isNotEmpty;

    // Thiếu relay kết nối được: thêm relay dự bị (không vượt [maxRelays]).
    final connectedAfter = connected;
    if (connectedAfter < minConnected) {
      _fewSince ??= now;
    } else {
      _fewSince = null;
    }
    final few = _fewSince != null && now.difference(_fewSince!) >= replaceAfter;
    final targetCount = broken.length + (few ? minConnected - connectedAfter : 0);
    var added = 0;
    while (added < targetCount && spares.isNotEmpty && active.length < maxRelays) {
      final spare = spares.removeAt(0);
      if (active.any((r) => r.url == spare.url)) continue;
      active = <RelayRecord>[...active, spare];
      added++;
      changed = true;
    }
    if (few) _fewSince = now;
    for (final url in broken) {
      _offlineSince.remove(url);
    }
    if (changed) {
      _directory = _directory.copyWith(active: active, spares: spares);
      unawaited(_save(_generation));
      _emit();
    }
    // Hết relay dự bị mà vẫn thiếu: tìm lại sớm (không dày hơn
    // [retryAfterFailure]).
    if (few && spares.isEmpty && added < targetCount) {
      final attempt = _directory.lastAttempt;
      if (attempt == null || now.difference(attempt) >= retryAfterFailure) unawaited(update());
    }
  }

  RelayOrigin? _originOf(String url) {
    for (final r in <RelayRecord>[..._directory.active, ..._directory.spares]) {
      if (r.url == url) return r.origin;
    }
    return null;
  }

  RelayRecord? _recordOf(String url) => _directory.recordOf(url);

  Future<void> _save(int generation) async {
    if (generation != _generation) return;
    try {
      await _store.saveRelayDirectory(_directory.encode());
    } catch (_) {
      // Lưu lại ở lần thay đổi sau.
    }
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(_directory);
  }

  void _setUpdating(bool value) {
    if (_updating == value) return;
    _updating = value;
    if (!_updatingChanges.isClosed) _updatingChanges.add(value);
  }
}
