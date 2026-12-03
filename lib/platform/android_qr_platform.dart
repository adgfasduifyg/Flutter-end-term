import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/qr_models.dart';

/// Module 3: phía Dart của kênh "haha/qr" (phía Kotlin: `HahaQrChannel.kt`).
///
/// Dart -> Kotlin:
/// | Lệnh                | Tham số                  | Trả về                         |
/// |---------------------|--------------------------|--------------------------------|
/// | `pickImage`         | -                        | {path} (bản sao trong cache) / null |
/// | `saveImage`         | bytes, fileName          | {location}                     |
/// | `shareImage`        | bytes, fileName, text    | -                              |
/// | `takeLaunchLink`    | -                        | link haha:// / null            |
/// | `deleteAll`         | -                        | {deleted} (số ảnh đã xoá)      |
///
/// Kotlin -> Dart: `onLink` {link} khi một link haha:// mở Haha lúc app đang
/// chạy; Dart trả true khi đã nhận (Kotlin không giữ lại cho takeLaunchLink).
/// Mã lỗi Kotlin (PlatformException.code): no_activity, busy, unreadable,
/// too_large, storage, bad_args, failed.
class AndroidQrPlatform {
  AndroidQrPlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName) {
    _links = StreamController<String>.broadcast();
    try {
      _channel.setMethodCallHandler(_handleCall);
    } catch (_) {
      // Không có Flutter binding (kiểm thử Dart thuần): không nhận link.
    }
  }

  static const String channelName = 'haha/qr';

  /// Link dài hơn thế này không phải link của Haha (link của Haha dài 78 ký
  /// tự). MainActivity được mở từ ngoài (exported), nên Dart kiểm tra lại.
  static const int maxLinkLength = 2000;

  final MethodChannel _channel;
  late final StreamController<String> _links;

  /// Link vừa đưa cho người nghe, để [takeLaunchLink] không trả lại nó lần
  /// nữa nếu Kotlin vẫn còn giữ.
  String? _deliveredLink;

  /// Link haha:// mở Haha trong lúc app đang chạy. Link đến khi chưa ai
  /// nghe (app đang khởi động) nằm lại phía Kotlin, đọc bằng [takeLaunchLink].
  Stream<String> get links => _links.stream;

  /// Link đã mở app, nếu có. Đọc xong thì Kotlin xoá.
  Future<String?> takeLaunchLink() async {
    final String? link;
    try {
      link = await _channel.invokeMethod<String>('takeLaunchLink');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
    final delivered = _deliveredLink;
    _deliveredLink = null;
    if (!_isHahaLink(link)) return null;
    // Cùng một link có thể đã đến người nghe trong lúc lệnh này đang chạy:
    // chỉ đưa ra một lần.
    return link == delivered ? null : link;
  }

  /// Mở trình chọn ảnh. Trả về đường dẫn một bản sao của ảnh trong cache
  /// của app (người gọi xoá sau khi đọc), hoặc null khi người dùng không chọn.
  Future<String?> pickImage() async {
    final result = await _invokeMap('pickImage');
    final path = result?['path'];
    return path is String && path.isNotEmpty ? path : null;
  }

  /// Lưu [png] vào Pictures/Haha. Trả về nơi đã lưu, ví dụ
  /// "Pictures/Haha/Haha-QR.png".
  Future<String> saveImage(Uint8List png, String fileName) async {
    final result = await _invokeMap('saveImage', <String, Object?>{
      'bytes': png,
      'fileName': fileName,
    });
    final location = result?['location'];
    return location is String ? location : 'Pictures/Haha/$fileName';
  }

  /// Mở bảng chia sẻ của Android với ảnh [png] và [text].
  Future<void> shareImage(Uint8List png, String fileName, String text) async {
    await _invokeMap('shareImage', <String, Object?>{
      'bytes': png,
      'fileName': fileName,
      'text': text,
    });
  }

  /// Xoá khẩn cấp: ảnh trong Pictures/Haha và file tạm. Trả về số ảnh đã xoá.
  Future<int> deleteAll() async {
    final result = await _invokeMap('deleteAll');
    final deleted = result?['deleted'];
    return deleted is int ? deleted : 0;
  }

  Future<Object?> _handleCall(MethodCall call) async {
    switch (call.method) {
      case 'onLink':
        final args = call.arguments;
        final link = args is Map ? args['link'] : null;
        if (link is! String || !_isHahaLink(link) || !_links.hasListener) return false;
        _deliveredLink = link;
        _links.add(link);
        return true;
      default:
        throw MissingPluginException('AndroidQrPlatform: unknown method ${call.method}');
    }
  }

  static bool _isHahaLink(String? link) =>
      link != null &&
      link.isNotEmpty &&
      link.length <= maxLinkLength &&
      link.toLowerCase().startsWith('haha:');

  Future<Map<Object?, Object?>?> _invokeMap(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMapMethod<Object?, Object?>(method, arguments);
    } on PlatformException catch (e) {
      throw QrPlatformException(_errorOf(e.code), e.message);
    } on MissingPluginException {
      throw const QrPlatformException(QrPlatformError.failed, 'no Android side');
    }
  }

  static QrPlatformError _errorOf(String code) {
    switch (code) {
      case 'no_activity':
        return QrPlatformError.noActivity;
      case 'unreadable':
      case 'too_large':
        return QrPlatformError.unreadable;
      case 'storage':
        return QrPlatformError.storage;
      default:
        return QrPlatformError.failed;
    }
  }
}
