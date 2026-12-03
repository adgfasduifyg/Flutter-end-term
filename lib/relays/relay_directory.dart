import 'dart:convert';

import '../domain/relay_models.dart';
import '../nostr/relay/relay_pool.dart';

/// Module 5: một relay Haha biết, kèm số đo lần tìm gần nhất.
class RelayRecord {
  const RelayRecord({
    required this.url,
    required this.origin,
    this.openMs,
    this.readMs,
    this.monitorMs,
  });

  final String url;
  final RelayOrigin origin;

  /// Đo từ điện thoại lúc tìm relay: mở kết nối, và một lượt hỏi-đáp.
  final int? openMs;
  final int? readMs;

  /// Độ trễ mở kết nối do các máy đo của nostr.watch ghi lại (trung vị).
  final int? monitorMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'u': url,
    'o': origin.name,
    if (openMs != null) 'op': openMs,
    if (readMs != null) 'rd': readMs,
    if (monitorMs != null) 'mn': monitorMs,
  };

  static RelayRecord? fromJson(Object? json) {
    if (json is! Map) return null;
    final url = json['u'];
    final origin = RelayOrigin.values.where((o) => o.name == json['o']).firstOrNull;
    if (url is! String || origin == null) return null;
    final normalized = RelayPool.normalizeRelayUrl(url);
    if (normalized == null) return null;
    int? number(Object? v) => v is int && v >= 0 ? v : null;
    return RelayRecord(
      url: normalized,
      origin: origin,
      openMs: number(json['op']),
      readMs: number(json['rd']),
      monitorMs: number(json['mn']),
    );
  }
}

/// Module 5: danh sách relay đang dùng và relay dự bị, lưu trong Isar
/// (`AppSettings.relayDirectory`, dạng JSON).
class RelayDirectory {
  const RelayDirectory({
    required this.active,
    this.spares = const <RelayRecord>[],
    this.lastUpdate,
    this.lastAttempt,
    this.nostrWatchReached = true,
  });

  /// Lúc đầu: chỉ có các relay có sẵn.
  factory RelayDirectory.initial(List<String> builtIn) => RelayDirectory(
    active: <RelayRecord>[
      for (final url in builtIn) RelayRecord(url: url, origin: RelayOrigin.builtIn),
    ],
  );

  /// Relay đang dùng: relay có sẵn, rồi relay người dùng tự thêm (module
  /// 8), rồi relay tìm được.
  final List<RelayRecord> active;

  /// Relay đạt yêu cầu nhưng chưa dùng, thay cho relay tìm được bị hỏng.
  final List<RelayRecord> spares;

  /// Lần tìm relay gần nhất đã xong.
  final DateTime? lastUpdate;

  /// Lần thử tìm gần nhất (kể cả khi lỗi), để không thử lại quá dày.
  final DateTime? lastAttempt;

  /// Lần tìm gần nhất có lấy được dữ liệu của nostr.watch.
  final bool nostrWatchReached;

  List<String> get activeUrls => <String>[for (final r in active) r.url];

  /// Module 8: relay người dùng tự thêm, theo thứ tự đã thêm.
  List<String> get userUrls => <String>[
    for (final r in active)
      if (r.origin == RelayOrigin.user) r.url,
  ];

  /// Relay Haha tự chọn (nostr.watch, dự phòng): được thay khi hỏng.
  static bool isFound(RelayRecord r) =>
      r.origin != RelayOrigin.builtIn && r.origin != RelayOrigin.user;

  RelayRecord? recordOf(String url) {
    for (final r in active) {
      if (r.url == url) return r;
    }
    return null;
  }

  RelayDirectory copyWith({
    List<RelayRecord>? active,
    List<RelayRecord>? spares,
    DateTime? lastUpdate,
    DateTime? lastAttempt,
    bool? nostrWatchReached,
  }) => RelayDirectory(
    active: active ?? this.active,
    spares: spares ?? this.spares,
    lastUpdate: lastUpdate ?? this.lastUpdate,
    lastAttempt: lastAttempt ?? this.lastAttempt,
    nostrWatchReached: nostrWatchReached ?? this.nostrWatchReached,
  );

  String encode() => jsonEncode(<String, Object?>{
    'v': 1,
    'active': <Object?>[for (final r in active) r.toJson()],
    'spares': <Object?>[for (final r in spares) r.toJson()],
    if (lastUpdate != null) 'updated': lastUpdate!.millisecondsSinceEpoch,
    if (lastAttempt != null) 'attempted': lastAttempt!.millisecondsSinceEpoch,
    'nw': nostrWatchReached,
  });

  /// Đọc lại bản đã lưu. Các relay có sẵn luôn có mặt (kể cả khi bản lưu
  /// hỏng hay đến từ một phiên bản có danh sách khác), ở đầu danh sách; rồi
  /// tới relay tự thêm (nhiều nhất [maxUser]), rồi relay tìm được.
  static RelayDirectory decode(
    String? text,
    List<String> builtIn, {
    int maxActive = RelayLimits.maxRelays,
    int maxUser = RelayLimits.maxUserRelays,
  }) {
    final initial = RelayDirectory.initial(builtIn);
    if (text == null || text.isEmpty) return initial;
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return initial;
    }
    if (json is! Map) return initial;
    List<RelayRecord> records(Object? list) => <RelayRecord>[
      if (list is List)
        for (final item in list) ?RelayRecord.fromJson(item),
    ];
    DateTime? time(Object? v) => v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;

    final builtInSet = builtIn.toSet();
    final saved = <RelayRecord>[
      for (final r in records(json['active']))
        if (!builtInSet.contains(r.url) && r.origin != RelayOrigin.builtIn) r,
    ];
    final active = <RelayRecord>[...initial.active];
    var users = 0;
    for (final r in saved.where((r) => r.origin == RelayOrigin.user)) {
      if (users >= maxUser || active.length >= maxActive) break;
      if (active.any((a) => a.url == r.url)) continue;
      active.add(r);
      users++;
    }
    for (final r in saved.where(isFound)) {
      if (active.length >= maxActive) break;
      if (!active.any((a) => a.url == r.url)) active.add(r);
    }
    return RelayDirectory(
      active: active,
      spares: <RelayRecord>[
        for (final r in records(json['spares']))
          if (!builtInSet.contains(r.url) && !active.any((a) => a.url == r.url)) r,
      ],
      lastUpdate: time(json['updated']),
      lastAttempt: time(json['attempted']),
      nostrWatchReached: json['nw'] != false,
    );
  }
}
