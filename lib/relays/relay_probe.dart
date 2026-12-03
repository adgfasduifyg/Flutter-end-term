import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../nostr/keys.dart';
import '../nostr/kinds.dart';
import '../nostr/nostr_event.dart';
import '../nostr/relay/relay_connection.dart';

/// Module 5: kết quả đo một relay từ điện thoại.
class RelayProbeResult {
  const RelayProbeResult({required this.open, required this.read, this.accepted = true});

  /// Mở kết nối (DNS, TCP, TLS, WebSocket; qua Tor thì cả mạch Tor).
  final Duration open;

  /// Một lượt hỏi-đáp: từ lúc gửi REQ tới lúc relay trả lời (EOSE).
  final Duration read;

  /// Relay nhận sự kiện thử của một người lạ (trả lời "OK", true). Relay chỉ
  /// cho thành viên, người trả phí hay người đã đăng nhập ghi thì không dùng
  /// được để nhắn tin.
  final bool accepted;

  int get openMs => open.inMilliseconds;
  int get readMs => read.inMilliseconds;
}

/// Module 5: đo độ trễ của một relay như máy đo của nostr.watch (`rtt-open`,
/// `rtt-read`): mở kết nối, hỏi một sự kiện không thể có (id toàn số 0) và
/// chờ relay trả lời "hết" (EOSE). Rồi thử ghi: gửi một sự kiện tạm
/// ([NostrKinds.relayWriteCheck], relay không lưu) ký bằng khoá dùng một lần
/// và chờ "OK" (kiểm tra như `rtt-write` của nostr.watch). Không gửi gì về
/// người dùng (không AUTH, không khoá công khai của người dùng).
class RelayProbe {
  const RelayProbe({required this.connector, this.timeout = const Duration(seconds: 6)});

  final RelayConnector connector;

  /// Quá thời gian này thì coi như relay không dùng được.
  final Duration timeout;

  static const String _subId = 'haha-probe';

  /// Sự kiện thử ghi: loại tạm, nội dung rỗng, khoá dùng một lần.
  static NostrEvent newWriteCheck() => NostrEvent.signed(
    keys: NostrKeyPair.generate(),
    kind: NostrKinds.relayWriteCheck,
    tags: const <List<String>>[],
    content: '',
    createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
  );

  /// Null khi không mở được, relay không trả lời, hoặc quá [timeout].
  /// [writeCheck]: sự kiện thử ghi dùng chung cho nhiều relay (tạo mới khi
  /// không có).
  Future<RelayProbeResult?> measure(String url, {NostrEvent? writeCheck}) async {
    WebSocketChannel? channel;
    StreamSubscription<dynamic>? sub;
    try {
      final watch = Stopwatch()..start();
      channel = connector(Uri.parse(url));
      await channel.ready.timeout(timeout);
      final open = watch.elapsed;

      final answered = Completer<Duration>();
      final okReply = Completer<bool>();
      final event = writeCheck ?? newWriteCheck();
      final readWatch = Stopwatch();
      sub = channel.stream.listen(
        (dynamic data) {
          if (data is! String || data.length > 256 * 1024) return;
          Object? message;
          try {
            message = jsonDecode(data);
          } on FormatException {
            return;
          }
          if (message is! List || message.length < 2) return;
          if (message[0] == 'OK' && message[1] == event.id) {
            if (!okReply.isCompleted) okReply.complete(_writeAccepted(message));
            return;
          }
          if (answered.isCompleted || message[1] != _subId) return;
          // EOSE là câu trả lời mong đợi; CLOSED (relay từ chối) cũng là một
          // câu trả lời, nhưng relay đó không dùng được.
          if (message[0] == 'EOSE') {
            answered.complete(readWatch.elapsed);
          } else if (message[0] == 'CLOSED') {
            answered.completeError(StateError('closed'));
          }
        },
        onError: (Object _) {
          if (!answered.isCompleted) answered.completeError(StateError('error'));
          if (!okReply.isCompleted) okReply.complete(false);
        },
        onDone: () {
          if (!answered.isCompleted) answered.completeError(StateError('done'));
          if (!okReply.isCompleted) okReply.complete(false);
        },
      );
      readWatch.start();
      channel.sink.add(
        jsonEncode(<Object>[
          'REQ',
          _subId,
          <String, Object>{
            'ids': <String>['0' * 64],
            'limit': 1,
          },
        ]),
      );
      final remaining = timeout - watch.elapsed;
      if (remaining <= Duration.zero) return null;
      final read = await answered.future.timeout(remaining);

      // Thử ghi. Không trả lời "OK" kịp lúc cũng coi như không nhận.
      channel.sink.add(jsonEncode(<Object>['EVENT', event.toJson()]));
      final accepted = await okReply.future.timeout(timeout, onTimeout: () => false);
      return RelayProbeResult(open: open, read: read, accepted: accepted);
    } catch (_) {
      return null;
    } finally {
      await sub?.cancel();
      final sink = channel?.sink;
      if (sink != null) {
        try {
          await sink.close().timeout(const Duration(seconds: 1));
        } catch (_) {
          // Đã đóng hoặc chưa từng mở.
        }
      }
    }
  }

  /// "OK" true là nhận. "OK" false kèm lý do `rate-limited:` (relay đang
  /// bảo gửi chậm lại, như nos.lol khi đo nhiều lần liền) vẫn tính là nhận
  /// người lạ; các lý do khác (`restricted:`, `auth-required:`, `blocked:`,
  /// `pow:`...) là không nhận.
  static bool _writeAccepted(List<dynamic> ok) {
    if (ok.length > 2 && ok[2] == true) return true;
    final reason = ok.length > 3 && ok[3] is String ? ok[3] as String : '';
    return reason.startsWith('rate-limited:');
  }

  /// Đo nhiều relay, tối đa [parallel] relay một lúc.
  Future<Map<String, RelayProbeResult>> measureAll(
    Iterable<String> urls, {
    int parallel = 8,
    bool Function()? cancelled,
  }) async {
    final queue = List<String>.of(urls);
    final results = <String, RelayProbeResult>{};
    // Ký một lần cho cả lượt đo (ký Schnorr bằng Dart thuần khá tốn).
    final writeCheck = queue.isEmpty ? null : newWriteCheck();
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        if (cancelled?.call() ?? false) return;
        final url = queue.removeAt(0);
        final result = await measure(url, writeCheck: writeCheck);
        if (result != null) results[url] = result;
      }
    }

    await Future.wait(<Future<void>>[for (var i = 0; i < parallel; i++) worker()]);
    return results;
  }
}
