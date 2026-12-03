/// Module 5: dữ liệu của màn "Relay đang dùng" và của Tor. Module 8: người
/// dùng tự thêm được tối đa [RelayLimits.maxUserRelays] relay của mình; các
/// relay có sẵn và relay Haha tự tìm thì người dùng không sửa được.
library;

import '../l10n/l10n.dart';

/// Tor chạy trong app.
enum TorState {
  /// Không dùng Tor (hoặc đã dừng).
  off,

  /// Đang khởi động, dựng mạch đầu tiên.
  starting,

  /// Đã sẵn sàng: kết nối relay đi qua Tor.
  on,

  /// Không khởi động được; Haha tự thử lại.
  failed,
}

/// Relay có trong danh sách là nhờ đâu.
enum RelayOrigin {
  /// Một trong 5 relay có sẵn trong Haha (luôn dùng, là chỗ gặp chung của
  /// mọi người dùng Haha).
  builtIn,

  /// Haha tự tìm từ dữ liệu đo relay của nostr.watch.
  nostrWatch,

  /// Relay công cộng dự phòng có sẵn trong Haha, chỉ dùng khi nostr.watch
  /// không trả lời.
  backup,

  /// Module 8: relay người dùng tự thêm. Luôn dùng (như relay có sẵn), không
  /// bị Haha thay hay bỏ, và được ghi đầu tiên trong danh sách hộp thư
  /// (kind 10050) để người khác gửi tin tới đó.
  user,
}

/// Module 8: giới hạn của danh sách relay tự thêm.
class RelayLimits {
  RelayLimits._();

  /// Người dùng thêm được nhiều nhất chừng này relay.
  static const int maxUserRelays = 10;

  /// Tổng số relay Haha kết nối (relay có sẵn + tự thêm + tự tìm).
  static const int maxRelays = 20;

  /// Địa chỉ relay dài hơn bị từ chối.
  static const int maxUrlLength = 200;
}

/// Module 8: lỗi khi thêm hay bỏ relay, [message] là câu tiếng Việt cho
/// người dùng.
class RelayListException implements Exception {
  const RelayListException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Module 8: kết quả kiểm tra một relay trước khi thêm.
class RelayCheck {
  const RelayCheck({
    required this.url,
    required this.reachable,
    this.acceptsStrangers = false,
    this.latencyMs,
  });

  /// Địa chỉ đã chuẩn hoá (ví dụ `wss://relay.example.com`).
  final String url;

  /// Mở được kết nối và relay trả lời.
  final bool reachable;

  /// Relay nhận tin của người chưa đăng nhập (dùng để nhắn tin được ngay).
  /// false: relay riêng, trả phí hay đòi đăng nhập; có thể vẫn dùng được
  /// nếu relay đó cho phép khoá của mình.
  final bool acceptsStrangers;

  /// Mở kết nối + một lượt hỏi-đáp (ms).
  final int? latencyMs;

  bool get ok => reachable && acceptsStrangers;

  /// Lý do không thêm khi kết nối thử thất bại.
  static String get unreachableMessage => l10n.couldNotConnectToThisRelay;
}

/// Trạng thái kết nối tới một relay.
enum RelayLinkState { connected, connecting, offline }

/// Một dòng của màn "Relay đang dùng".
class RelayView {
  const RelayView({required this.url, required this.origin, required this.state, this.latencyMs});

  /// Ví dụ `wss://relay.damus.io`.
  final String url;
  final RelayOrigin origin;
  final RelayLinkState state;

  /// Thời gian mở kết nối gần nhất (ms), hoặc kết quả đo lúc tìm relay.
  final int? latencyMs;

  /// Tên máy để hiện: `relay.damus.io`.
  String get host {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return url;
    final path = uri.path == '/' ? '' : uri.path;
    return '${uri.host}${uri.hasPort ? ':${uri.port}' : ''}$path';
  }
}

/// Toàn bộ thông tin của màn "Relay đang dùng".
class RelayOverview {
  const RelayOverview({
    this.relays = const <RelayView>[],
    this.viaTor = false,
    this.torState = TorState.off,
    this.lastUpdate,
    this.nextUpdate,
    this.nostrWatchReached = true,
    this.updating = false,
  });

  /// Relay đang dùng, theo thứ tự: relay có sẵn, relay tự thêm, rồi relay
  /// tìm được.
  final List<RelayView> relays;

  /// Người dùng đã chọn kết nối qua Tor.
  final bool viaTor;
  final TorState torState;

  /// Lần tìm relay gần nhất đã xong, null khi chưa tìm lần nào.
  final DateTime? lastUpdate;

  /// Lần tìm tiếp theo (mỗi tuần một lần).
  final DateTime? nextUpdate;

  /// false khi lần tìm gần nhất không lấy được dữ liệu của nostr.watch.
  final bool nostrWatchReached;

  /// Đang tìm và đo relay.
  final bool updating;

  int get connectedCount => relays.where((r) => r.state == RelayLinkState.connected).length;

  /// Module 8: số relay người dùng đã tự thêm.
  int get userCount => relays.where((r) => r.origin == RelayOrigin.user).length;
}

/// 26/11/2026: the latency dot next to a relay the user added: green under
/// 200 ms, yellow from 200 to 1000 ms, red over 1000 ms (or no answer).
enum LatencyLevel { good, fair, poor, unknown }

LatencyLevel latencyLevelOf(int? ms) {
  if (ms == null) return LatencyLevel.unknown;
  if (ms < 200) return LatencyLevel.good;
  if (ms <= 1000) return LatencyLevel.fair;
  return LatencyLevel.poor;
}
