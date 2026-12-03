import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/relay_models.dart';
import '../domain/services.dart';
import '../platform/android_tor_platform.dart';

/// Module 5: Tor không khởi động được (mạng chặn Tor, hết thời gian chờ).
class TorUnavailableException implements Exception {
  const TorUnavailableException(this.reason);

  final String reason;

  @override
  String toString() => 'TorUnavailableException: $reason';
}

/// Module 5: [TorService] trên kênh "haha/tor" (Kotlin chạy `TorService` của
/// tor-android trong chính tiến trình của Haha).
class TorServiceImpl implements TorService {
  TorServiceImpl({required this._platform, this.startTimeout = const Duration(minutes: 3)}) {
    _updatesSub = _platform.updates.listen(_apply);
  }

  /// Lần khởi động đầu tiên phải tải danh sách nút Tor: có thể mất tới vài
  /// phút trên mạng chậm.
  final Duration startTimeout;

  final TorPlatform _platform;
  late final StreamSubscription<TorStatusUpdate> _updatesSub;
  final ValueNotifier<TorState> _state = ValueNotifier<TorState>(TorState.off);
  int? _socksPort;

  /// Người đang chờ Tor sẵn sàng.
  Completer<int>? _ready;

  /// Tăng mỗi lần dừng: câu trả lời của một lệnh khởi động cũ bị bỏ qua.
  int _stops = 0;

  @override
  ValueListenable<TorState> get state => _state;

  /// Cổng SOCKS khi Tor đang chạy.
  int? get socksPort => _state.value == TorState.on ? _socksPort : null;

  @override
  Future<int> start() async {
    final port = socksPort;
    if (port != null) return port;
    final ready = _ready ??= Completer<int>();
    _state.value = TorState.starting;
    final stops = _stops;
    try {
      final reply = await _platform.start();
      if (stops == _stops) _apply(reply);
    } catch (error) {
      if (stops == _stops) _fail('start: $error');
    }
    return ready.future.timeout(
      startTimeout,
      onTimeout: () {
        _fail('timeout');
        throw const TorUnavailableException('timeout');
      },
    );
  }

  @override
  Future<void> stop() async {
    _stops++;
    _fail('stopped');
    _state.value = TorState.off;
    _socksPort = null;
    try {
      await _platform.stop();
    } catch (_) {
      // Đã dừng.
    }
  }

  @override
  Future<void> deleteData() async {
    _stops++;
    _fail('stopped');
    _state.value = TorState.off;
    _socksPort = null;
    await _platform.deleteData();
  }

  Future<void> dispose() => _updatesSub.cancel();

  void _apply(TorStatusUpdate update) {
    switch (update.status) {
      case 'ON':
        final port = update.socksPort;
        // Haha đã dừng Tor và không ai chờ: tin muộn, bỏ qua.
        if (_state.value == TorState.off && _ready == null) return;
        if (port == null) {
          // Đã có mạch nhưng chưa biết cổng: Kotlin báo lại khi biết.
          if (_state.value != TorState.on) _state.value = TorState.starting;
          return;
        }
        _socksPort = port;
        _state.value = TorState.on;
        final ready = _ready;
        _ready = null;
        if (ready != null && !ready.isCompleted) ready.complete(port);
      case 'STARTING':
        // Chỉ khi có người đang chờ: sau lệnh dừng, Tor vẫn tắt.
        if (_ready != null && _state.value != TorState.on) _state.value = TorState.starting;
      case 'STOPPING':
        // Tor tự dừng khi chưa ai dừng nó: lỗi (sẽ thử lại).
        if (_state.value == TorState.off) return;
        _socksPort = null;
        _fail(update.error ?? update.status);
      case 'OFF':
        // Một tin "OFF" cũ có thể đến ngay sau lệnh khởi động: chỉ là lỗi khi
        // Tor đang chạy.
        if (_state.value != TorState.on) return;
        _socksPort = null;
        _fail(update.error ?? update.status);
      default:
        _socksPort = null;
        _fail(update.error ?? update.status);
    }
  }

  void _fail(String reason) {
    if (_state.value != TorState.off) _state.value = TorState.failed;
    final ready = _ready;
    _ready = null;
    if (ready != null && !ready.isCompleted) {
      ready.completeError(TorUnavailableException(reason));
      // Người chờ có thể đã bỏ đi (hết thời gian): không báo lỗi không ai bắt.
      ready.future.ignore();
    }
  }
}
