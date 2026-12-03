import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

/// Module 7: một kết nối thẳng tới máy bên kia: một kênh dữ liệu tin cậy,
/// đúng thứ tự (WebRTC data channel, xem `webrtc_peer_link.dart`). Kiểm thử
/// dùng một cặp kết nối giả trong bộ nhớ.
///
/// Cách dựng (không "trickle": mọi địa chỉ ICE nằm sẵn trong SDP, để chỉ
/// cần MỘT tín hiệu mỗi chiều):
/// * máy gửi file: [createOffer] -> gửi offer -> nhận answer -> [acceptAnswer];
/// * máy nhận file: nhận offer -> [acceptOffer] -> gửi answer;
/// * cả hai: [waitOpen], rồi [send] / [messages], cuối cùng [close].
abstract class PeerLink {
  /// SDP offer đã có đủ địa chỉ ICE (chờ thu thập tối đa vài giây).
  Future<String> createOffer();

  /// Nhận SDP offer của máy kia, trả về SDP answer đã có đủ địa chỉ ICE.
  Future<String> acceptOffer(String offerSdp);

  /// Nhận SDP answer của máy kia.
  Future<void> acceptAnswer(String answerSdp);

  /// Chờ kênh dữ liệu mở. Ném [PeerLinkException] khi hai máy không nối
  /// thẳng được trong [timeout] (mạng chặn kết nối thẳng).
  Future<void> waitOpen(Duration timeout);

  /// Các gói nhận được, theo thứ tự (luồng một người nghe, có bộ đệm).
  Stream<Uint8List> get messages;

  /// Gửi một gói (tối đa [PeerLink.maxMessageBytes]); chờ khi bộ đệm gửi đã
  /// đầy. Ném [PeerLinkException] khi kết nối đã đóng.
  Future<void> send(Uint8List data);

  /// Xong khi kết nối đã đóng hoặc hỏng.
  Future<void> get closed;

  Future<void> close();

  /// Gói lớn nhất gửi được qua mọi bản WebRTC.
  static const int maxMessageBytes = 64 * 1024;
}

/// Tạo kết nối thẳng mới cho mỗi lần truyền.
abstract class PeerLinkFactory {
  /// [offerer]: máy gửi file (tạo offer và kênh dữ liệu).
  Future<PeerLink> create({required bool offerer});
}

enum PeerLinkFailure {
  /// Không nối thẳng được (ICE thất bại, hết giờ chờ mở kết nối).
  noRoute,

  /// Kết nối đã đóng (máy kia tắt app, mất mạng giữa chừng).
  closed,

  /// Máy kia không trả lời trong thời gian chờ.
  timeout,

  /// Lỗi khác của WebRTC.
  failed,
}

class PeerLinkException implements Exception {
  const PeerLinkException(this.failure, [this.detail]);

  final PeerLinkFailure failure;
  final String? detail;

  @override
  String toString() => 'PeerLinkException(${failure.name})${detail == null ? '' : ': $detail'}';
}

/// Hàng đợi các gói nhận được: lấy lần lượt, có hạn chờ.
class FrameQueue {
  FrameQueue(Stream<Uint8List> source) {
    _sub = source.listen(_add, onError: (Object _) => _finish(), onDone: _finish);
  }

  late final StreamSubscription<Uint8List> _sub;
  final ListQueue<Uint8List> _frames = ListQueue<Uint8List>();
  Completer<void>? _waiter;
  bool _closed = false;

  void _add(Uint8List frame) {
    _frames.add(frame);
    _wake();
  }

  void _finish() {
    _closed = true;
    _wake();
  }

  void _wake() {
    final waiter = _waiter;
    _waiter = null;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
  }

  /// Gói đầu hàng đợi, hoặc null khi chưa có gói nào.
  Uint8List? poll() => _frames.isEmpty ? null : _frames.removeFirst();

  /// Gói tiếp theo. Ném [PeerLinkException] khi kết nối đóng hoặc quá
  /// [timeout] mà chưa có gói nào.
  Future<Uint8List> next(Duration timeout) async {
    final deadline = DateTime.now().add(timeout);
    while (true) {
      final frame = poll();
      if (frame != null) return frame;
      if (_closed) throw const PeerLinkException(PeerLinkFailure.closed);
      final left = deadline.difference(DateTime.now());
      if (left <= Duration.zero) throw const PeerLinkException(PeerLinkFailure.timeout);
      final waiter = _waiter ??= Completer<void>();
      try {
        await waiter.future.timeout(left);
      } on TimeoutException {
        throw const PeerLinkException(PeerLinkFailure.timeout);
      }
    }
  }

  Future<void> cancel() async {
    _finish();
    await _sub.cancel();
  }
}
