import 'dart:async';
import 'dart:convert';

import '../domain/chat_models.dart';
import '../nostr/kinds.dart';
import '../nostr/nostr_event.dart';
import '../nostr/relay/relay_connection.dart';
import '../nostr/relay/relay_pool.dart';
import '../l10n/l10n.dart';

/// Module 5: một relay tìm được trong dữ liệu của nostr.watch.
class RelayCandidate {
  const RelayCandidate({
    required this.url,
    required this.rttOpenMs,
    this.rttReadMs,
    this.monitors = 1,
  });

  final String url;

  /// Trung vị độ trễ mở kết nối do các máy đo ghi lại (ms).
  final int rttOpenMs;

  /// Trung vị độ trễ một lượt hỏi-đáp (ms), null khi không máy đo nào ghi.
  final int? rttReadMs;

  /// Số máy đo có ghi về relay này.
  final int monitors;

  @override
  String toString() => 'RelayCandidate($url, $rttOpenMs/$rttReadMs ms, $monitors)';
}

/// Module 5: lấy danh sách relay kèm độ trễ từ nostr.watch.
///
/// nostr.watch không có danh sách tĩnh: các máy đo (monitor) của nó kiểm tra
/// relay đều đặn và đăng kết quả lên chính mạng Nostr theo NIP-66, trên các
/// relay riêng của nostr.watch ([monitorRelays]); trang https://nostr.watch
/// cũng đọc dữ liệu từ đó. Haha làm như trang này:
/// 1. hỏi kind 10166 để biết các máy đo,
/// 2. hỏi kind 30166 của các máy đo đó trong 2 ngày qua (mỗi sự kiện là kết
///    quả đo một relay: `rtt-open`, `rtt-read`, yêu cầu `R`, NIP-11...),
/// 3. gộp theo relay ([aggregate]).
///
/// Đây chỉ là gợi ý: Haha còn tự đo từ điện thoại trước khi dùng
/// (`RelayManager`), nên dữ liệu sai hay giả không làm hỏng việc nhắn tin.
class NostrWatchSource {
  NostrWatchSource({
    this.monitorRelays = defaultMonitorRelays,
    this.queryTimeout = const Duration(seconds: 25),
    this.allowInsecure = false,
  });

  /// Relay nơi các máy đo của nostr.watch đăng kết quả (theo mã nguồn
  /// `@nostrwatch/route66`, github.com/sandwichfarm/nostr-watch).
  static const List<String> defaultMonitorRelays = <String>[
    'wss://relay.nostr.watch',
    'wss://relaypag.es',
    'wss://monitorlizard.nostr1.com',
  ];

  /// Relay dành riêng cho việc khác (dữ liệu đo, hồ sơ người dùng), không
  /// dùng để nhắn tin.
  static const Set<String> excludedHosts = <String>{
    'relay.nostr.watch',
    'history.nostr.watch',
    'relaypag.es',
    'monitorlizard.nostr1.com',
    'purplepag.es',
    'user.kindpag.es',
    'relay.nostr.band',
  };

  /// Tên máy có các chữ này thường là relay thử nghiệm hay đã tắt (ví dụ
  /// `dm-test-...-disabled.samt.st`, `...test.workers.dev`): không dùng. Bỏ
  /// nhầm một relay tốt cũng không sao (còn hàng trăm relay khác).
  static const List<String> unsuitableHostWords = <String>[
    'test',
    'disabled',
    'staging',
    'sandbox',
  ];

  /// Chỉ lấy kết quả đo mới hơn chừng này.
  static const Duration maxReportAge = Duration(days: 2);

  /// Tối đa số kết quả đo hỏi mỗi lần (khoảng 1-3 KB mỗi kết quả).
  static const int maxReports = 1500;

  /// Tối đa số máy đo dùng.
  static const int maxMonitors = 20;

  final List<String> monitorRelays;
  final Duration queryTimeout;

  /// Nhận cả relay `ws://` (chỉ dùng trong kiểm thử với relay giả trên máy).
  final bool allowInsecure;

  /// Hỏi nostr.watch qua [connector] (trực tiếp hoặc qua Tor). Ném lỗi khi
  /// không relay nào của nostr.watch trả lời.
  Future<List<RelayCandidate>> fetch({
    required RelayConnector connector,
    Duration connectTimeout = const Duration(seconds: 15),
    required DateTime now,
  }) async {
    if (monitorRelays.isEmpty) throw const NostrWatchException();
    final pool = RelayPool(
      relays: monitorRelays,
      connector: connector,
      connectTimeout: connectTimeout,
      // Không tự giới thiệu (AUTH) với relay của nostr.watch.
      maxBackoff: const Duration(seconds: 5),
    );
    try {
      final connected = Completer<void>();
      final statusSub = pool.status.listen((s) {
        if (s == ConnectionStatus.connected && !connected.isCompleted) connected.complete();
      });
      pool.start();
      // Chờ ít nhất một relay mở (relay chưa mở xong thì query vẫn chờ nó).
      try {
        if (pool.currentStatus != ConnectionStatus.connected) {
          await connected.future.timeout(
            connectTimeout,
            onTimeout: () => throw const NostrWatchException(),
          );
        }
      } finally {
        await statusSub.cancel();
      }

      final announcements = await pool.query(
        <Map<String, dynamic>>[
          <String, dynamic>{
            'kinds': <int>[NostrKinds.relayMonitorAnnouncement],
            'limit': 100,
          },
        ],
        timeout: queryTimeout,
        verifySignatures: false,
      );
      if (announcements.relaysAnswered == 0) throw const NostrWatchException();
      final monitors = monitorsOf(announcements.events);

      final since = now.subtract(maxReportAge).millisecondsSinceEpoch ~/ 1000;
      final reports = await pool.query(
        <Map<String, dynamic>>[
          <String, dynamic>{
            'kinds': <int>[NostrKinds.relayDiscovery],
            if (monitors.isNotEmpty) 'authors': monitors,
            'since': since,
            'limit': maxReports,
          },
        ],
        timeout: queryTimeout,
        verifySignatures: false,
      );
      if (reports.relaysAnswered == 0) throw const NostrWatchException();
      return aggregate(reports.events, allowInsecure: allowInsecure, since: since);
    } finally {
      await pool.close();
    }
  }

  /// Khoá công khai của các máy đo đo mạng thường (clearnet), mới nhất trước.
  static List<String> monitorsOf(Iterable<NostrEvent> announcements) {
    final latest = <String, NostrEvent>{};
    for (final event in announcements) {
      if (event.kind != NostrKinds.relayMonitorAnnouncement) continue;
      final networks = event.tagValues('n');
      if (networks.isNotEmpty && !networks.contains('clearnet')) continue;
      final known = latest[event.pubkey];
      if (known == null || known.createdAt < event.createdAt) latest[event.pubkey] = event;
    }
    final sorted = latest.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return <String>[for (final e in sorted.take(maxMonitors)) e.pubkey];
  }

  /// Gộp các kết quả đo theo relay. Bỏ relay:
  /// - không phải `wss://` trên mạng thường (Tor, I2P, `.onion`...),
  /// - trả phí, đòi đăng nhập (NIP-42) để ghi, đòi PoW, hạn chế người ghi
  ///   (theo thẻ `R` hoặc mục `limitation` của NIP-11 trong nội dung),
  /// - ghi rõ không nhận kind 1059 (tin nhắn riêng NIP-17),
  /// - dành cho việc khác ([excludedHosts]),
  /// - có đường dẫn hay tham số sau tên máy (`/inbox`, `/chat`, `?x=`...:
  ///   relay riêng cho một việc, thường chỉ nhận tin của chủ relay),
  /// - tên có chữ cho thấy là relay thử nghiệm hay đã tắt
  ///   ([unsuitableHostWords]),
  /// - không có số đo `rtt-open`.
  /// Mỗi máy đo chỉ tính kết quả mới nhất cho một relay.
  static List<RelayCandidate> aggregate(
    Iterable<NostrEvent> reports, {
    bool allowInsecure = false,
    int? since,
  }) {
    // relay -> máy đo -> kết quả mới nhất
    final byRelay = <String, Map<String, NostrEvent>>{};
    final rejected = <String>{};
    for (final event in reports) {
      if (event.kind != NostrKinds.relayDiscovery) continue;
      if (since != null && event.createdAt < since) continue;
      final dValues = event.tagValues('d');
      if (dValues.isEmpty) continue;
      final url = RelayPool.normalizeRelayUrl(dValues.first);
      if (url == null || !_usableUrl(url, allowInsecure)) continue;
      final perMonitor = byRelay.putIfAbsent(url, () => <String, NostrEvent>{});
      final known = perMonitor[event.pubkey];
      if (known == null || known.createdAt < event.createdAt) perMonitor[event.pubkey] = event;
    }

    final candidates = <RelayCandidate>[];
    byRelay.forEach((url, perMonitor) {
      final opens = <int>[];
      final reads = <int>[];
      for (final event in perMonitor.values) {
        if (!_suitable(event)) {
          rejected.add(url);
          return;
        }
        final open = _rtt(event, 'rtt-open');
        if (open != null) opens.add(open);
        final read = _rtt(event, 'rtt-read');
        if (read != null) reads.add(read);
      }
      if (opens.isEmpty) return;
      candidates.add(
        RelayCandidate(
          url: url,
          rttOpenMs: _median(opens),
          rttReadMs: reads.isEmpty ? null : _median(reads),
          monitors: opens.length,
        ),
      );
    });
    candidates.sort((a, b) {
      final byOpen = a.rttOpenMs.compareTo(b.rttOpenMs);
      return byOpen != 0 ? byOpen : a.url.compareTo(b.url);
    });
    return candidates;
  }

  static bool _usableUrl(String url, bool allowInsecure) {
    final uri = Uri.parse(url);
    if (uri.scheme != 'wss' && !(allowInsecure && uri.scheme == 'ws')) return false;
    final host = uri.host.toLowerCase();
    if (host.endsWith('.onion') || host.endsWith('.i2p') || host.endsWith('.loki')) return false;
    if (!allowInsecure && (host == 'localhost' || InternetAddressCheck.isPrivate(host))) {
      return false;
    }
    if ((uri.path.isNotEmpty && uri.path != '/') || uri.hasQuery) return false;
    if (unsuitableHostWords.any(host.contains)) return false;
    return !excludedHosts.contains(host);
  }

  /// Kết quả đo của một máy đo có cho thấy relay dùng được để nhắn tin.
  static bool _suitable(NostrEvent event) {
    final networks = event.tagValues('n');
    if (networks.isNotEmpty && !networks.contains('clearnet')) return false;
    final requirements = event.tagValues('R').map((r) => r.trim().toLowerCase()).toSet();
    // "auth": đòi đăng nhập; Haha không đăng nhập khi gửi để relay không
    // biết ai gửi gói tin. "writes": chỉ cho một số người ghi.
    const refused = <String>{'payment', 'auth', 'pow', 'writes'};
    if (requirements.any(refused.contains)) return false;
    final kinds = event.tagValues('k').map((k) => k.trim()).toSet();
    if (kinds.contains('!${NostrKinds.giftWrap}')) return false;
    return _nip11Allows(event.content);
  }

  /// Mục `limitation` của tài liệu NIP-11 (nếu máy đo đặt nó trong nội dung).
  static bool _nip11Allows(String content) {
    if (content.isEmpty || content.length > 64 * 1024) return true;
    Object? doc;
    try {
      doc = jsonDecode(content);
    } on FormatException {
      return true;
    }
    if (doc is! Map) return true;
    final limitation = doc['limitation'];
    if (limitation is! Map) return true;
    if (limitation['payment_required'] == true) return false;
    if (limitation['auth_required'] == true) return false;
    if (limitation['restricted_writes'] == true) return false;
    final pow = limitation['min_pow_difficulty'];
    if (pow is num && pow > 0) return false;
    return true;
  }

  static int? _rtt(NostrEvent event, String name) {
    final values = event.tagValues(name);
    if (values.isEmpty) return null;
    final value = int.tryParse(values.first.trim());
    // Số âm hay quá lớn là dữ liệu hỏng.
    if (value == null || value <= 0 || value > 120000) return null;
    return value;
  }

  static int _median(List<int> values) {
    final sorted = List<int>.of(values)..sort();
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[middle];
    return (sorted[middle - 1] + sorted[middle]) ~/ 2;
  }
}

/// Không hỏi được nostr.watch (mạng chặn, relay của nostr.watch ngừng chạy).
class NostrWatchException implements Exception {
  const NostrWatchException();

  @override
  String toString() => l10n.nostrwatchexceptionNostrWatchDidNotAnswer;
}

/// Địa chỉ IP trong mạng nội bộ (không phải relay công cộng).
class InternetAddressCheck {
  InternetAddressCheck._();

  static bool isPrivate(String host) {
    final parts = host.split('.');
    if (parts.length != 4) {
      final h = host.toLowerCase();
      return h == '::1' || h.startsWith('fe80:') || h.startsWith('fc') || h.startsWith('fd');
    }
    final numbers = parts.map(int.tryParse).toList();
    if (numbers.any((n) => n == null || n < 0 || n > 255)) return false;
    final a = numbers[0]!;
    final b = numbers[1]!;
    return a == 10 ||
        a == 127 ||
        a == 0 ||
        (a == 169 && b == 254) ||
        (a == 172 && b >= 16 && b <= 31) ||
        (a == 192 && b == 168) ||
        (a == 100 && b >= 64 && b <= 127);
  }
}
