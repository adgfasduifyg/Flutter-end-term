import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../domain/qr_models.dart';
import '../domain/services.dart';
import '../platform/android_qr_platform.dart';

/// Module 3: [QrService] trên Android.
///
/// - Camera và đọc mã trong ảnh: gói mobile_scanner (CameraX + ML Kit
///   Barcode Scanning bản đóng gói sẵn trong app, chạy hoàn toàn trên máy,
///   không gửi ảnh đi đâu). Dịch vụ gửi số liệu sử dụng của ML Kit bị tắt
///   trong AndroidManifest (xem mục "TransportBackendDiscovery").
/// - Quyền camera: permission_handler.
/// - Chọn ảnh, lưu ảnh, chia sẻ ảnh và link haha://: kênh "haha/qr"
///   ([AndroidQrPlatform]).
class QrServiceImpl implements QrService {
  QrServiceImpl({
    required this._platform,
    @visibleForTesting Future<List<String>> Function(String path)? decodeImage,
  }) : _decodeImage = decodeImage ?? _decodeWithMlKit;

  final AndroidQrPlatform _platform;
  final Future<List<String>> Function(String path) _decodeImage;

  @override
  Future<CameraAccess> cameraAccess() async {
    try {
      return _accessOf(await ph.Permission.camera.status);
    } catch (_) {
      return CameraAccess.denied;
    }
  }

  @override
  Future<CameraAccess> requestCameraAccess() async {
    try {
      return _accessOf(await ph.Permission.camera.request());
    } catch (_) {
      // Không có màn hình nào, hoặc đang có một lần hỏi quyền khác.
      return CameraAccess.denied;
    }
  }

  static CameraAccess _accessOf(ph.PermissionStatus status) {
    if (status.isGranted || status.isLimited) return CameraAccess.granted;
    // Trên Android chỉ một lần hỏi mới biết được "chặn hẳn"; kiểm tra thường
    // báo "denied" và lần hỏi sau sẽ trả về permanentlyDenied.
    if (status.isPermanentlyDenied || status.isRestricted) return CameraAccess.permanentlyDenied;
    return CameraAccess.denied;
  }

  @override
  Widget buildCamera({
    required ValueChanged<String> onDetect,
    required WidgetBuilder errorBuilder,
  }) {
    return _LiveCamera(onDetect: onDetect, errorBuilder: errorBuilder);
  }

  @override
  Future<List<String>?> scanImageFromGallery() async {
    final path = await _platform.pickImage();
    if (path == null) return null;
    try {
      return await _decodeImage(path);
    } finally {
      // Bản sao chỉ dùng để đọc mã: xoá ngay, không giữ ảnh của người dùng.
      try {
        await File(path).delete();
      } catch (_) {
        // Xoá khẩn cấp và lần chọn ảnh sau cũng dọn thư mục này.
      }
    }
  }

  /// Đọc mã QR trong ảnh bằng ML Kit (qua mobile_scanner), không cần mở
  /// camera và không cần quyền nào.
  static Future<List<String>> _decodeWithMlKit(String path) async {
    final BarcodeCapture? capture;
    try {
      capture = await MobileScannerPlatform.instance.analyzeImage(
        path,
        formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
      );
    } catch (e) {
      throw QrPlatformException(QrPlatformError.unreadable, e.toString());
    }
    return _textsOf(capture);
  }

  @override
  Future<String> saveImage(Uint8List png, {required String fileName}) =>
      _platform.saveImage(png, fileName);

  @override
  Future<void> shareImage(Uint8List png, {required String fileName, required String text}) =>
      _platform.shareImage(png, fileName, text);

  @override
  Stream<String> get openedLinks => _platform.links;

  @override
  Future<String?> takeLaunchLink() => _platform.takeLaunchLink();

  @override
  Future<void> deleteAll() async {
    await _platform.deleteAll();
  }
}

/// Nội dung chữ của các mã QR trong [capture], bỏ mã rỗng.
List<String> _textsOf(BarcodeCapture? capture) {
  if (capture == null) return const <String>[];
  return <String>[
    for (final barcode in capture.barcodes)
      if ((barcode.rawValue ?? barcode.displayValue)?.trim() case final String text
          when text.isNotEmpty)
        text,
  ];
}

/// Khung camera của mobile_scanner: chỉ tìm mã QR (nhanh hơn tìm mọi loại
/// mã vạch), camera sau. Tắt camera khi khung bị gỡ khỏi màn hình (đổi sang
/// thẻ "Mã của tôi", rời màn hình) và khi app xuống nền.
class _LiveCamera extends StatefulWidget {
  const _LiveCamera({required this.onDetect, required this.errorBuilder});

  final ValueChanged<String> onDetect;
  final WidgetBuilder errorBuilder;

  @override
  State<_LiveCamera> createState() => _LiveCameraState();
}

class _LiveCameraState extends State<_LiveCamera> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
    // Báo lại cùng một mã sau mỗi 500 ms: màn hình tự bỏ qua mã đang xử lý.
    detectionTimeoutMs: 500,
  );

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final text in _textsOf(capture)) {
      widget.onDetect(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      errorBuilder: (context, _) => widget.errorBuilder(context),
      // Trong lúc camera khởi động: để thấy nền tối của khung (không chớp
      // một ô đen khác màu).
      placeholderBuilder: (_) => const SizedBox.expand(),
    );
  }
}
