import 'dart:async';

/// Tín hiệu huỷ một việc đang chạy (mã hoá, truyền file). Gọi [cancel] một
/// lần; mọi nơi đang chờ [whenCancelled] được báo ngay.
class CancelSignal {
  final Completer<void> _done = Completer<void>();

  bool get isCancelled => _done.isCompleted;

  Future<void> get whenCancelled => _done.future;

  void cancel() {
    if (!_done.isCompleted) _done.complete();
  }
}
