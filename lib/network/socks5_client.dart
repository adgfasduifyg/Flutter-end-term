import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../l10n/l10n.dart';

/// Module 5: lỗi khi proxy SOCKS5 (Tor chạy trong app) không mở được kết nối.
class Socks5Exception implements IOException {
  const Socks5Exception(this.message, {this.replyCode});

  final String message;

  /// Mã trả lời SOCKS5 (RFC 1928), null khi lỗi trước bước CONNECT.
  final int? replyCode;

  @override
  String toString() => 'Socks5Exception: $message';
}

/// Module 5: mở kết nối TCP tới một máy chủ qua proxy SOCKS5 (RFC 1928,
/// RFC 1929), dùng cho Tor.
///
/// Tên miền được gửi nguyên cho Tor (ATYP 3), nên điện thoại không tự tra
/// DNS: nhà mạng không thấy Haha đang tìm relay nào, và relay chỉ thấy địa
/// chỉ của nút thoát Tor.
///
/// [isolationKey] được gửi làm tên đăng nhập SOCKS: Tor dùng một mạch riêng
/// cho mỗi tên khác nhau (IsolateSOCKSAuth, bật sẵn), nên hai relay khác
/// nhau không thấy cùng một nút thoát và khó ghép hai kết nối là của một
/// người.
class Socks5Client {
  const Socks5Client({
    this.proxyHost = '127.0.0.1',
    required this.proxyPort,
    this.timeout = const Duration(seconds: 60),
  });

  final String proxyHost;
  final int proxyPort;

  /// Thời gian chờ tối đa cho cả bước nối tới proxy và bước Tor dựng mạch.
  final Duration timeout;

  static const int _version = 5;
  static const int _methodNoAuth = 0x00;
  static const int _methodUserPass = 0x02;
  static const int _methodNone = 0xFF;
  static const int _cmdConnect = 0x01;
  static const int _atypIpv4 = 0x01;
  static const int _atypDomain = 0x03;
  static const int _atypIpv6 = 0x04;

  /// Mở đường tới [host]:[port]. Trả về socket đã qua proxy, chưa mã hoá
  /// TLS (xem [connectSecure]).
  Future<Socket> connect(String host, int port, {String? isolationKey}) async {
    final (socket, reader) = await _handshake(host, port, isolationKey);
    return _ProxiedSocket(socket, reader.takeOver());
  }

  /// Như [connect] rồi bắt tay TLS với [host] (kiểm tra chứng chỉ như bình
  /// thường, [context] chỉ dùng trong kiểm thử).
  Future<SecureSocket> connectSecure(
    String host,
    int port, {
    String? isolationKey,
    SecurityContext? context,
  }) async {
    final (socket, reader) = await _handshake(host, port, isolationKey);
    if (reader.hasExtraBytes) {
      socket.destroy();
      throw Socks5Exception(l10n.theProxySentUnexpectedDataBefore);
    }
    // SecureSocket.secure lấy socket gốc; lượt nghe của bước SOCKS phải
    // dừng để không nuốt dữ liệu TLS.
    reader.pause();
    return SecureSocket.secure(socket, host: host, context: context).timeout(
      timeout,
      onTimeout: () {
        socket.destroy();
        throw Socks5Exception(l10n.tlsHandshakeTimedOut);
      },
    );
  }

  Future<(Socket, _SocksReader)> _handshake(String host, int port, String? isolationKey) async {
    if (host.isEmpty || port <= 0 || port > 65535) {
      throw Socks5Exception(l10n.invalidAddress);
    }
    final hostBytes = utf8.encode(host);
    if (hostBytes.length > 255) throw Socks5Exception(l10n.hostNameTooLong);
    final user = isolationKey == null ? null : utf8.encode(isolationKey);
    if (user != null && (user.isEmpty || user.length > 255)) {
      throw Socks5Exception(l10n.invalidCircuitIsolationKey);
    }

    final socket = await Socket.connect(proxyHost, proxyPort, timeout: timeout);
    final reader = _SocksReader(socket);
    try {
      await _exchange(
        socket,
        reader,
        host,
        hostBytes,
        port,
        user,
      ).timeout(timeout, onTimeout: () => throw Socks5Exception(l10n.proxyTimedOut));
      return (socket, reader);
    } catch (_) {
      reader.cancel();
      socket.destroy();
      rethrow;
    }
  }

  Future<void> _exchange(
    Socket socket,
    _SocksReader reader,
    String host,
    List<int> hostBytes,
    int port,
    List<int>? user,
  ) async {
    // Lời chào: phiên bản 5 và cách đăng nhập (không có, hoặc tên/mật khẩu).
    socket.add(<int>[_version, 1, if (user == null) _methodNoAuth else _methodUserPass]);
    final choice = await reader.read(2);
    if (choice[0] != _version) throw Socks5Exception(l10n.theProxyIsNotSocks5);
    if (choice[1] == _methodNone) throw Socks5Exception(l10n.theProxyRefusedTheLoginMethod);
    if (choice[1] == _methodUserPass) {
      if (user == null) throw Socks5Exception(l10n.theProxyWantsAPassword);
      // RFC 1929. Tor không kiểm tra mật khẩu, chỉ dùng để tách mạch.
      socket.add(<int>[0x01, user.length, ...user, 1, 0x78]);
      final auth = await reader.read(2);
      if (auth[1] != 0x00) throw Socks5Exception(l10n.theProxyRefusedTheLogin);
    } else if (choice[1] != _methodNoAuth) {
      throw Socks5Exception(l10n.theProxyChoseAnUnsupportedLogin);
    }

    final ip = InternetAddress.tryParse(host);
    socket.add(<int>[
      _version,
      _cmdConnect,
      0x00,
      if (ip == null) ...<int>[_atypDomain, hostBytes.length, ...hostBytes],
      if (ip != null && ip.type == InternetAddressType.IPv4) ...<int>[_atypIpv4, ...ip.rawAddress],
      if (ip != null && ip.type == InternetAddressType.IPv6) ...<int>[_atypIpv6, ...ip.rawAddress],
      (port >> 8) & 0xFF,
      port & 0xFF,
    ]);

    final head = await reader.read(4);
    if (head[0] != _version) throw Socks5Exception(l10n.badSocks5Reply);
    if (head[1] != 0x00) {
      throw Socks5Exception(_replyText(head[1]), replyCode: head[1]);
    }
    // Địa chỉ mà proxy đã gắn (không dùng), rồi 2 byte cổng.
    switch (head[3]) {
      case _atypIpv4:
        await reader.read(4 + 2);
      case _atypIpv6:
        await reader.read(16 + 2);
      case _atypDomain:
        final length = (await reader.read(1))[0];
        await reader.read(length + 2);
      default:
        throw Socks5Exception(l10n.badSocks5Reply);
    }
  }

  /// Ý nghĩa mã trả lời (RFC 1928 và các mã riêng của Tor cho dịch vụ .onion).
  static String _replyText(int code) {
    switch (code) {
      case 0x01:
        return l10n.generalProxyError;
      case 0x02:
        return l10n.theProxyDoesNotAllowThe;
      case 0x03:
        return l10n.networkUnreachable;
      case 0x04:
        return l10n.hostUnreachable;
      case 0x05:
        return l10n.connectionRefusedByTheHost;
      case 0x06:
        return l10n.connectionThroughTorTimedOut;
      case 0x07:
        return l10n.theProxyDoesNotSupportThe;
      case 0x08:
        return l10n.theProxyDoesNotSupportThe2;
      default:
        return l10n.theProxyReturnedError(code);
    }
  }

  /// [HttpClient] đi qua proxy này: dùng cho WebSocket tới relay
  /// (`WebSocket.connect(customClient: ...)`) và cho các yêu cầu HTTPS khi
  /// bật Tor. Mỗi máy chủ đích có mạch Tor riêng (xem [isolationKey]).
  HttpClient httpClient({SecurityContext? context}) {
    final client = HttpClient(context: context)
      // Không có proxy HTTP nào khác: mọi kết nối đi qua [connectionFactory].
      ..findProxy = ((_) => 'DIRECT')
      ..connectionFactory = (uri, _, _) {
        final secure = uri.scheme == 'https' || uri.scheme == 'wss';
        final port = uri.hasPort ? uri.port : (secure ? 443 : 80);
        final key = 'haha:${uri.host}';
        final Future<Socket> socket = secure
            ? connectSecure(uri.host, port, isolationKey: key, context: context)
            : connect(uri.host, port, isolationKey: key);
        return Future<ConnectionTask<Socket>>.value(
          ConnectionTask.fromSocket(socket, () {
            // Huỷ giữa chừng: đóng socket nếu nó vẫn mở được sau đó.
            unawaited(socket.then((s) => s.destroy(), onError: (Object _) {}));
          }),
        );
      };
    return client;
  }
}

/// Đọc từng phần trả lời của proxy trên một lượt nghe socket duy nhất.
class _SocksReader {
  _SocksReader(Socket socket) {
    _subscription = socket.listen(
      (data) {
        _buffer.add(data);
        _wake();
      },
      onError: (Object error) {
        _error = error;
        _wake();
      },
      onDone: () {
        _closed = true;
        _wake();
      },
      cancelOnError: true,
    );
  }

  late final StreamSubscription<Uint8List> _subscription;
  final BytesBuilder _buffer = BytesBuilder();
  Completer<void>? _waiting;
  Object? _error;
  bool _closed = false;

  bool get hasExtraBytes => _buffer.isNotEmpty;

  void _wake() {
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete();
  }

  /// Đúng [count] byte tiếp theo.
  Future<Uint8List> read(int count) async {
    while (_buffer.length < count) {
      if (_error != null) throw Socks5Exception(l10n.proxyConnectionError(_error!));
      if (_closed) throw Socks5Exception(l10n.theProxyClosedTheConnection);
      final waiting = _waiting = Completer<void>();
      await waiting.future;
    }
    final all = _buffer.takeBytes();
    if (all.length > count) _buffer.add(Uint8List.sublistView(all, count));
    return Uint8List.sublistView(all, 0, count);
  }

  void pause() => _subscription.pause();

  void cancel() => unawaited(_subscription.cancel());

  /// Giao lượt nghe (và các byte đã nhận thừa) cho socket bọc ngoài.
  (StreamSubscription<Uint8List>, Uint8List) takeOver() {
    _subscription.pause();
    return (_subscription, _buffer.takeBytes());
  }
}

/// Socket đã qua bước SOCKS5. Dữ liệu đến được đọc từ chính lượt nghe của
/// bước bắt tay (một socket chỉ nghe được một lần), phần ghi đi thẳng vào
/// socket gốc.
class _ProxiedSocket extends Stream<Uint8List> implements Socket {
  _ProxiedSocket(this._inner, (StreamSubscription<Uint8List>, Uint8List) handover)
    : _source = handover.$1 {
    final leftover = handover.$2;
    _controller = StreamController<Uint8List>(
      sync: true,
      onListen: () {
        if (leftover.isNotEmpty) _controller.add(leftover);
        _source.resume();
      },
      onPause: _source.pause,
      onResume: _source.resume,
      onCancel: _source.cancel,
    );
    _source
      ..onData(_controller.add)
      ..onError(_controller.addError)
      ..onDone(() => unawaited(_controller.close()));
  }

  final Socket _inner;
  final StreamSubscription<Uint8List> _source;
  late final StreamController<Uint8List> _controller;

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _controller.stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  Encoding get encoding => _inner.encoding;

  @override
  set encoding(Encoding value) => _inner.encoding = value;

  @override
  void add(List<int> data) => _inner.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) => _inner.addError(error, stackTrace);

  @override
  Future<void> addStream(Stream<List<int>> stream) => _inner.addStream(stream);

  @override
  Future<void> close() => _inner.close();

  @override
  Future<void> get done => _inner.done;

  @override
  Future<void> flush() => _inner.flush();

  @override
  void write(Object? object) => _inner.write(object);

  @override
  void writeAll(Iterable<dynamic> objects, [String separator = '']) =>
      _inner.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _inner.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _inner.writeln(object);

  @override
  InternetAddress get address => _inner.address;

  @override
  int get port => _inner.port;

  @override
  InternetAddress get remoteAddress => _inner.remoteAddress;

  @override
  int get remotePort => _inner.remotePort;

  @override
  bool setOption(SocketOption option, bool enabled) => _inner.setOption(option, enabled);

  @override
  Uint8List getRawOption(RawSocketOption option) => _inner.getRawOption(option);

  @override
  void setRawOption(RawSocketOption option) => _inner.setRawOption(option);

  @override
  void destroy() => _inner.destroy();
}
