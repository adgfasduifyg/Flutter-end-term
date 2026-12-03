import 'dart:io';
import 'dart:typed_data';

import '../domain/file_models.dart';
import 'dart_file_cipher.dart';
import 'file_platform.dart';
import 'haha_file_format.dart';

/// [FilePlatform] bằng Dart thuần, dùng cho kiểm thử (máy tính, không có
/// Android): "Download" là thư mục [downloadsDir], trình chọn file là hàm
/// [picker] do bài kiểm thử đặt. Chỉ hợp với file nhỏ (mã hoá Dart chậm).
class DartFilePlatform implements FilePlatform {
  DartFilePlatform({required this.cacheDir, required this.downloadsDir, this.picker});

  final String cacheDir;
  final String downloadsDir;

  /// Trả về file "người dùng chọn"; null = không chọn gì.
  Future<PickedFile?> Function()? picker;

  @override
  Future<PickedFile?> pickFile() async => picker?.call();

  @override
  Future<String> blobDirectory() async => '$cacheDir/haha_files';

  @override
  Future<EncryptedFile> encryptToBlob({
    required String source,
    required String blobPath,
    required Uint8List key,
    required Uint8List salt,
    required Uint8List noncePrefix,
    required int maxPlainSize,
    void Function(double fraction)? onProgress,
    CancelSignal? cancel,
  }) async {
    final file = File(source);
    if (!await file.exists()) throw const FilePlatformException(FilePlatformError.unreadable);
    final size = await file.length();
    if (size > maxPlainSize) throw const FilePlatformException(FilePlatformError.tooLarge);
    if (cancel?.isCancelled ?? false) {
      throw const FilePlatformException(FilePlatformError.cancelled);
    }
    try {
      final info = await DartFileCipher.encryptFile(
        sourcePath: source,
        blobPath: blobPath,
        key: key,
        salt: salt,
        noncePrefix: noncePrefix,
        onProgress: onProgress,
      );
      if (cancel?.isCancelled ?? false) {
        await File(blobPath).delete();
        throw const FilePlatformException(FilePlatformError.cancelled);
      }
      return EncryptedFile(sha256Hex: info.sha256Hex, blobSize: info.size, plainSize: size);
    } on FileSystemException {
      throw const FilePlatformException(FilePlatformError.unreadable);
    }
  }

  @override
  Future<void> decryptToFile({
    required String blobPath,
    required Uint8List key,
    required String outPath,
    void Function(double fraction)? onProgress,
  }) async {
    final out = File(outPath);
    await out.parent.create(recursive: true);
    try {
      await DartFileCipher.decryptFile(
        blobPath: blobPath,
        outPath: outPath,
        key: key,
        onProgress: onProgress,
      );
    } on FormatException {
      if (await out.exists()) await out.delete();
      throw const FilePlatformException(FilePlatformError.badBlob);
    } on FileSystemException {
      if (await out.exists()) await out.delete();
      throw const FilePlatformException(FilePlatformError.storage);
    }
  }

  @override
  Future<String> saveToDownloads({
    required String blobPath,
    required Uint8List key,
    required String fileName,
    required String mimeType,
    void Function(double fraction)? onProgress,
  }) async {
    final dir = Directory('$downloadsDir/Haha');
    await dir.create(recursive: true);
    // Trùng tên thì thêm " (1)", " (2)"... như Android.
    var name = fileName;
    final dot = fileName.lastIndexOf('.');
    final stem = dot > 0 ? fileName.substring(0, dot) : fileName;
    final ext = dot > 0 ? fileName.substring(dot) : '';
    for (var i = 1; await File('${dir.path}/$name').exists(); i++) {
      name = '$stem ($i)$ext';
    }
    try {
      await DartFileCipher.decryptFile(
        blobPath: blobPath,
        outPath: '${dir.path}/$name',
        key: key,
        onProgress: onProgress,
      );
    } on FormatException {
      throw const FilePlatformException(FilePlatformError.badBlob);
    } on FileSystemException {
      throw const FilePlatformException(FilePlatformError.storage);
    }
    return 'Download/Haha/$name';
  }

  @override
  Future<Uint8List> decryptToMemory({
    required String blobPath,
    required Uint8List key,
    required int maxPlainSize,
  }) async {
    final blob = File(blobPath);
    if (!await blob.exists()) throw const FilePlatformException(FilePlatformError.badBlob);
    if (await blob.length() > HahaFileFormat.encryptedSize(maxPlainSize)) {
      throw const FilePlatformException(FilePlatformError.tooLarge);
    }
    // Máy tính không có RAM-disk riêng: giải mã ra file tạm rồi đọc và xoá.
    final out = File('$blobPath.preview');
    try {
      await DartFileCipher.decryptFile(blobPath: blobPath, outPath: out.path, key: key);
      return await out.readAsBytes();
    } on FormatException {
      throw const FilePlatformException(FilePlatformError.badBlob);
    } on FileSystemException {
      throw const FilePlatformException(FilePlatformError.storage);
    } finally {
      if (await out.exists()) await out.delete();
    }
  }

  @override
  Future<int> deleteSavedFiles() async {
    // Máy tính không có MediaStore: xoá cả thư mục Download/Haha.
    final dir = Directory('$downloadsDir/Haha');
    if (!await dir.exists()) return 0;
    final count = await dir.list(recursive: true).where((e) => e is File).length;
    await dir.delete(recursive: true);
    return count;
  }
}
