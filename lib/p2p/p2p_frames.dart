import 'dart:typed_data';

import 'peer_link.dart';

/// Module 7: các gói trên kênh dữ liệu của một lần nối thẳng. Byte đầu là
/// loại gói, số nguyên 8 byte theo thứ tự big-endian.
///
/// Trình tự:
/// 1. Cả hai: [hello] (mã xác nhận khoá phiên, `P2pSessionKeys.helloMac`).
/// 2. Máy gửi: [key] (khoá file đã bọc bằng khoá phiên).
/// 3. Máy nhận: [resume] (số byte đã có từ lần trước, để gửi tiếp).
/// 4. Máy gửi: nhiều [data] (vị trí + dữ liệu khối mã hoá), máy nhận trả
///    [ack] mỗi 1 MiB đã ghi; máy gửi không đi trước quá [P2pFrames.window].
/// 5. Máy gửi: [done]. Máy nhận kiểm tra mã băm rồi trả [result].
/// Bất kỳ lúc nào: [error] rồi đóng kết nối.
class P2pFrames {
  P2pFrames._();

  static const int hello = 1;
  static const int key = 2;
  static const int resume = 3;
  static const int data = 4;
  static const int ack = 5;
  static const int done = 6;
  static const int result = 7;
  static const int error = 8;

  /// Phần đầu của gói [data]: loại + vị trí.
  static const int dataHeader = 9;

  /// Dữ liệu tối đa trong một gói [data].
  static const int maxPayload = PeerLink.maxMessageBytes - dataHeader;

  /// Máy gửi không gửi trước quá chừng này so với [ack] mới nhất.
  static const int window = 8 * 1024 * 1024;

  /// Máy nhận trả [ack] sau mỗi chừng này byte.
  static const int ackEvery = 1024 * 1024;

  /// Mã lỗi trong gói [error].
  static const int errorBadHello = 1;
  static const int errorBadKey = 2;
  static const int errorBadData = 3;
  static const int errorStorage = 4;
  static const int errorCancelled = 5;

  static Uint8List withBytes(int type, List<int> bytes) =>
      Uint8List(1 + bytes.length)
        ..[0] = type
        ..setRange(1, 1 + bytes.length, bytes);

  static Uint8List withNumber(int type, int value) {
    final out = Uint8List(9);
    out[0] = type;
    ByteData.sublistView(out).setUint64(1, value);
    return out;
  }

  static Uint8List dataFrame(int offset, Uint8List payload) {
    if (payload.length > maxPayload) throw ArgumentError('Payload too large');
    final out = Uint8List(dataHeader + payload.length);
    out[0] = data;
    ByteData.sublistView(out).setUint64(1, offset);
    out.setRange(dataHeader, out.length, payload);
    return out;
  }

  static Uint8List single(int type, [int? value]) =>
      value == null ? Uint8List.fromList(<int>[type]) : Uint8List.fromList(<int>[type, value]);

  static int typeOf(Uint8List frame) => frame.isEmpty ? 0 : frame[0];

  /// Số 8 byte sau byte loại. Ném [FormatException] khi gói quá ngắn.
  static int numberOf(Uint8List frame) {
    if (frame.length < 9) throw const FormatException('Frame too short');
    return ByteData.sublistView(frame).getUint64(1);
  }

  /// Phần sau byte loại.
  static Uint8List bodyOf(Uint8List frame) => Uint8List.sublistView(frame, 1);

  /// Dữ liệu của gói [data].
  static Uint8List payloadOf(Uint8List frame) => Uint8List.sublistView(frame, dataHeader);

  /// Byte thứ hai (mã lỗi, kết quả); -1 khi không có.
  static int byteOf(Uint8List frame) => frame.length >= 2 ? frame[1] : -1;
}
