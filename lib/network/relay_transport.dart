import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../nostr/relay/relay_connection.dart';
import 'socks5_client.dart';

/// Module 5: đường đi của mọi kết nối tới relay Nostr (nhắn tin, tìm relay,
/// đo relay): thẳng ra Internet, hoặc qua Tor chạy trong app (SOCKS5 trên
/// 127.0.0.1).
///
/// Chỉ dùng cho relay Nostr. File đi thẳng giữa hai máy bằng WebRTC (module
/// 7, `lib/p2p/`), không qua lớp này; khi Tor bật, Haha hỏi trước từng file.
///
/// Khi bật Tor, không có đường dự phòng đi thẳng: nếu Tor chưa sẵn sàng thì
/// Haha chờ, không lặng lẽ để lộ địa chỉ IP cho relay.
class RelayTransport {
  /// Kết nối thẳng. [connector] chỉ đổi trong kiểm thử.
  const RelayTransport.direct({this._connector}) : socks = null;

  /// Qua Tor, với cổng SOCKS mà Tor báo.
  const RelayTransport.tor(Socks5Client this.socks) : _connector = null;

  final Socks5Client? socks;
  final RelayConnector? _connector;

  bool get viaTor => socks != null;

  /// Tor cần dựng mạch trước khi mở kết nối: chờ lâu hơn.
  Duration get connectTimeout => viaTor ? const Duration(seconds: 60) : const Duration(seconds: 15);

  /// Thời gian chờ khi đo một relay lúc tìm relay.
  Duration get probeTimeout => viaTor ? const Duration(seconds: 30) : const Duration(seconds: 6);

  /// Mở WebSocket tới relay theo đường đi này.
  RelayConnector get connector {
    final custom = _connector;
    if (custom != null) return custom;
    final proxy = socks;
    if (proxy == null) return defaultRelayConnector;
    return (Uri uri) => torRelayConnector(proxy, uri);
  }
}

/// WebSocket tới relay qua Tor. Ping mỗi 60 giây và cùng User-Agent chung
/// ([relayUserAgent]) như kết nối thẳng.
WebSocketChannel torRelayConnector(Socks5Client socks, Uri uri) => IOWebSocketChannel.connect(
  uri,
  pingInterval: const Duration(seconds: 60),
  connectTimeout: const Duration(seconds: 60),
  customClient: socks.httpClient()..userAgent = relayUserAgent,
);
