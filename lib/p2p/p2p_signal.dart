import 'dart:convert';

import '../nostr/crypto/hex.dart';

/// Module 7: các loại tín hiệu giữa hai app Haha (nội dung JSON của rumor
/// kind 1822, trong gift wrap tạm kind 21059).
enum P2pSignalType {
  /// Máy gửi: "tôi đang mở Haha và còn giữ file [P2pSignal.transferId]".
  have,

  /// Máy nhận: "tôi đang mở Haha và chờ file này, gửi đi". Máy gửi trả lời
  /// bằng [offer].
  ready,

  /// Máy gửi: SDP offer (WebRTC) và khoá tạm của phiên.
  offer,

  /// Máy nhận: SDP answer và khoá tạm của phiên.
  answer,

  /// Kết thúc: [P2pSignal.reason] cho biết vì sao.
  bye,
}

/// Lý do trong tín hiệu [P2pSignalType.bye].
class P2pByeReason {
  P2pByeReason._();

  /// Máy nhận đã có đủ file rồi.
  static const String done = 'done';

  /// Máy gửi không còn file này (đã hết 72 giờ, hoặc đã xoá).
  static const String gone = 'gone';
}

/// Một tín hiệu. [encode]/[decode] kiểm tra kỹ mọi trường: tín hiệu đến từ
/// mạng, dù đã được xác thực chữ ký của người gửi.
class P2pSignal {
  const P2pSignal({
    required this.type,
    required this.transferId,
    this.sessionId,
    this.sdp,
    this.ephemeralKey,
    this.reason,
  });

  /// Phiên bản định dạng.
  static const int version = 1;

  /// SDP dài hơn bị bỏ (SDP của Haha chỉ khoảng 1-3 KB).
  static const int maxSdpLength = 16 * 1024;

  final P2pSignalType type;

  /// Mã lần truyền (32 hex), giống thẻ `haha_transfer` của tin nhắn file.
  final String transferId;

  /// Mã phiên (32 hex, ngẫu nhiên mỗi lần nối): offer và answer phải khớp.
  final String? sessionId;
  final String? sdp;

  /// Khoá công khai tạm (64 hex, secp256k1) của phiên, chỉ dùng một lần.
  final String? ephemeralKey;
  final String? reason;

  String encode() => jsonEncode(<String, Object?>{
    'v': version,
    't': type.name,
    'id': transferId,
    if (sessionId != null) 's': sessionId,
    if (sdp != null) 'sdp': sdp,
    if (ephemeralKey != null) 'k': ephemeralKey,
    if (reason != null) 'r': reason,
  });

  /// Null khi [text] không phải tín hiệu hợp lệ.
  static P2pSignal? decode(String text) {
    if (text.length > maxSdpLength + 1024) return null;
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map || json['v'] != version) return null;
    final map = json;
    final type = P2pSignalType.values.where((t) => t.name == map['t']).firstOrNull;
    final id = json['id'];
    if (type == null || id is! String || !Hex.isLowercase(id, 32)) return null;
    final session = json['s'];
    final sdp = json['sdp'];
    final key = json['k'];
    final reason = json['r'];
    if (session != null && (session is! String || !Hex.isLowercase(session, 32))) return null;
    if (sdp != null && (sdp is! String || sdp.isEmpty || sdp.length > maxSdpLength)) return null;
    if (key != null && (key is! String || !Hex.isLowercase(key, 64))) return null;
    if (reason != null && (reason is! String || reason.length > 32)) return null;
    if ((type == P2pSignalType.offer || type == P2pSignalType.answer) &&
        (session == null || sdp == null || key == null)) {
      return null;
    }
    return P2pSignal(
      type: type,
      transferId: id,
      sessionId: session as String?,
      sdp: sdp as String?,
      ephemeralKey: key as String?,
      reason: reason as String?,
    );
  }
}
