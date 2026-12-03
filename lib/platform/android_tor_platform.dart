import 'dart:async';

import 'package:flutter/services.dart';

/// Module 5: trạng thái Tor mà Kotlin báo.
class TorStatusUpdate {
  const TorStatusUpdate({required this.status, this.socksPort, this.error});

  /// "ON", "STARTING", "STOPPING", "OFF" (hằng số của `TorService` trong
  /// tor-android) hoặc "ERROR".
  final String status;

  /// Cổng SOCKS trên 127.0.0.1 khi [status] là "ON".
  final int? socksPort;
  final String? error;

  static TorStatusUpdate fromMap(Object? raw) {
    if (raw is! Map) return const TorStatusUpdate(status: 'ERROR', error: 'bad_reply');
    final status = raw['status'];
    final port = raw['socksPort'];
    final error = raw['error'];
    return TorStatusUpdate(
      status: status is String ? status : 'ERROR',
      socksPort: port is int && port > 0 && port < 65536 ? port : null,
      error: error is String ? error : null,
    );
  }
}

/// Module 5: điều khiển Tor của Android (kiểm thử dùng bản giả).
abstract class TorPlatform {
  Stream<TorStatusUpdate> get updates;
  Future<TorStatusUpdate> start();
  Future<TorStatusUpdate> status();
  Future<void> stop();
  Future<void> deleteData();
}

/// Module 5: phía Dart của kênh "haha/tor" (phía Kotlin: `HahaTorChannel.kt`,
/// dùng `TorService` của thư viện tor-android, Tor chạy ngay trong app).
///
/// Dart -> Kotlin:
/// | Lệnh         | Trả về                                    |
/// |--------------|-------------------------------------------|
/// | `start`      | {status, socksPort?} lúc gọi              |
/// | `stop`       | -                                         |
/// | `status`     | {status, socksPort?}                      |
/// | `deleteData` | - (dừng Tor rồi xoá thư mục dữ liệu Tor)  |
///
/// Kotlin -> Dart: `onStatus` {status, socksPort?, error?} mỗi khi Tor đổi
/// trạng thái (khởi động xong khi mạch đầu tiên dựng xong: "ON").
class AndroidTorPlatform implements TorPlatform {
  AndroidTorPlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName) {
    try {
      _channel.setMethodCallHandler(_handleCall);
    } catch (_) {
      // Không có Flutter binding (kiểm thử Dart thuần).
    }
  }

  static const String channelName = 'haha/tor';

  final MethodChannel _channel;
  final StreamController<TorStatusUpdate> _updates = StreamController<TorStatusUpdate>.broadcast();

  @override
  Stream<TorStatusUpdate> get updates => _updates.stream;

  @override
  Future<TorStatusUpdate> start() async =>
      TorStatusUpdate.fromMap(await _channel.invokeMethod<Object?>('start'));

  @override
  Future<TorStatusUpdate> status() async =>
      TorStatusUpdate.fromMap(await _channel.invokeMethod<Object?>('status'));

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');

  @override
  Future<void> deleteData() => _channel.invokeMethod<void>('deleteData');

  Future<Object?> _handleCall(MethodCall call) async {
    if (call.method == 'onStatus') {
      if (!_updates.isClosed) _updates.add(TorStatusUpdate.fromMap(call.arguments));
      return true;
    }
    throw MissingPluginException(call.method);
  }
}
