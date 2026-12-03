import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

import '../theme/app_text_styles.dart';

/// Module 3: ma trận ô đen/trắng của một mã QR, tính bằng gói `qr` (Dart
/// thuần, không cần mạng hay Kotlin).
///
/// Mức sửa lỗi M (đọc được khi hỏng khoảng 15 % mã): link
/// `haha://contact/npub1…` (78 ký tự) vừa mã phiên bản 5, tức 37 x 37 ô, đủ
/// to để camera điện thoại đọc nhanh từ xa. Mức cao hơn làm mã dày hơn mà
/// không cần thiết cho một mã hiện trên màn hình.
class QrMatrix {
  QrMatrix._(this.size, this._dark);

  /// Tạo ma trận cho [data]. Ném [InputTooLongException] khi [data] quá dài
  /// cho một mã QR (không bao giờ xảy ra với link của Haha).
  factory QrMatrix.encode(String data) {
    final code = QrCode(
      payload: QrPayload.fromString(data),
      errorCorrectLevel: QrErrorCorrectLevel.medium,
    );
    final image = QrImage(code);
    final size = image.moduleCount;
    final dark = List<bool>.generate(size * size, (i) => image.isDark(i ~/ size, i % size));
    return QrMatrix._(size, dark);
  }

  /// Số ô mỗi cạnh (37 với link của Haha).
  final int size;
  final List<bool> _dark;

  bool isDark(int row, int col) => _dark[row * size + col];

  /// Tất cả ô đen gộp thành một [Path], mỗi đoạn ô đen liền nhau trên một
  /// hàng là một hình chữ nhật. Vẽ một path duy nhất thì giữa hai ô kề nhau
  /// không có đường kẻ mảnh (lỗi hay gặp khi vẽ từng ô với kích thước lẻ).
  Path toPath(double moduleSize, {Offset origin = Offset.zero}) {
    final path = Path();
    for (var row = 0; row < size; row++) {
      var col = 0;
      while (col < size) {
        if (!isDark(row, col)) {
          col++;
          continue;
        }
        final start = col;
        while (col < size && isDark(row, col)) {
          col++;
        }
        path.addRect(
          Rect.fromLTWH(
            origin.dx + start * moduleSize,
            origin.dy + row * moduleSize,
            (col - start) * moduleSize,
            moduleSize,
          ),
        );
      }
    }
    return path;
  }
}

/// Màu của mã: luôn đen trên trắng, kể cả ở chế độ tối, vì máy quét cần độ
/// tương phản (mã sáng trên nền tối nhiều máy không đọc được).
class QrColors {
  QrColors._();

  static const Color dark = Color(0xFF000000);
  static const Color light = Color(0xFFFFFFFF);
}

/// Mã QR của [data] vẽ trong một ô vuông [size] x [size], đen trên nền
/// trong suốt (đặt nó lên thẻ trắng, như khung "QR card" của màn 18).
///
/// Chỉ vẽ phần mã, không có lề trắng: thẻ trắng xung quanh làm lề (vùng yên
/// tĩnh mà chuẩn QR yêu cầu, ít nhất 4 ô).
class QrCodeView extends StatelessWidget {
  const QrCodeView({super.key, required this.data, required this.size, this.semanticLabel});

  final String data;
  final double size;

  /// Đọc cho người dùng trình đọc màn hình, ví dụ "Mã QR của bạn".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final matrix = QrMatrix.encode(data);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: QrPainter(matrix)),
      ),
    );
  }
}

/// Vẽ [matrix] vừa khít ô vuông nhỏ nhất của khung vẽ.
class QrPainter extends CustomPainter {
  QrPainter(this.matrix);

  final QrMatrix matrix;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final module = side / matrix.size;
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    canvas.drawPath(matrix.toPath(module, origin: origin), Paint()..color = QrColors.dark);
  }

  @override
  bool shouldRepaint(QrPainter oldDelegate) => oldDelegate.matrix != matrix;
}

/// Vẽ ảnh PNG để "Lưu ảnh" và "Chia sẻ": mã QR của [data] trên nền trắng có
/// lề, rồi [title] (đậm) và [caption] (xám) bên dưới nếu có.
///
/// Mỗi ô của mã rộng đúng [modulePixels] điểm ảnh (số nguyên), nên ảnh luôn
/// sắc nét và vẫn đọc được khi bị thu nhỏ hay nén lại trong app chat khác.
/// Ảnh khoảng 750 x 900 điểm ảnh với giá trị mặc định.
///
/// Phải chạy khi Flutter đã sẵn sàng (cần `dart:ui` để vẽ và nén PNG).
Future<Uint8List> renderQrPng({
  required String data,
  String? title,
  String? caption,
  int modulePixels = 16,
}) async {
  final matrix = QrMatrix.encode(data);
  final m = modulePixels.toDouble();
  final codeSize = matrix.size * m;
  // 5 ô lề (chuẩn yêu cầu ít nhất 4).
  final margin = 5 * m;
  final width = codeSize + 2 * margin;
  final textWidth = codeSize;

  TextPainter? painter(String? text, double fontSize, FontWeight weight, Color color) {
    if (text == null || text.isEmpty) return null;
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: fontSize,
          fontWeight: weight,
          color: color,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: textWidth);
  }

  final titlePainter = painter(title, m * 2.6, FontWeight.w700, QrColors.dark);
  final captionPainter = painter(caption, m * 1.5, FontWeight.w400, const Color(0xFF8E8E93));

  var height = margin + codeSize + margin;
  double? titleTop;
  double? captionTop;
  if (titlePainter != null || captionPainter != null) {
    // Chữ nằm trong phần lề dưới, cách mã một khoảng nhỏ.
    var y = margin + codeSize + m * 1.5;
    if (titlePainter != null) {
      titleTop = y;
      y += titlePainter.height + m * 0.4;
    }
    if (captionPainter != null) {
      captionTop = y;
      y += captionPainter.height;
    }
    height = y + margin;
  }

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(Rect.fromLTWH(0, 0, width, height), Paint()..color = QrColors.light);
  canvas.drawPath(
    matrix.toPath(m, origin: Offset(margin, margin)),
    // Ô có cạnh nguyên điểm ảnh: tắt khử răng cưa để cạnh ô đen tuyệt đối.
    Paint()
      ..color = QrColors.dark
      ..isAntiAlias = false,
  );
  if (titlePainter != null) {
    titlePainter.paint(canvas, Offset((width - titlePainter.width) / 2, titleTop!));
    titlePainter.dispose();
  }
  if (captionPainter != null) {
    captionPainter.paint(canvas, Offset((width - captionPainter.width) / 2, captionTop!));
    captionPainter.dispose();
  }

  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width.round(), height.ceil());
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('PNG encoding failed');
      return bytes.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}
