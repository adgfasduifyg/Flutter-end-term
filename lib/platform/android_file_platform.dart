import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/file_models.dart';
import '../files/file_platform.dart';

/// Phía Dart của kênh "haha/files" (phía Kotlin: `HahaFileChannel.kt`).
///
/// Dart -> Kotlin:
/// | Lệnh              | Tham số                                                    | Trả về                          |
/// |-------------------|------------------------------------------------------------|---------------------------------|
/// | `pickFile`        | -                                                          | {uri, name, size, mime} / null  |
/// | `encrypt`         | task, source, blobPath, key, salt, noncePrefix, maxSize    | {sha256, blobSize, plainSize}   |
/// | `saveToDownloads` | task, blobPath, key, fileName, mimeType                    | {location}                      |
/// | `decryptToMemory` | task, blobPath, key, maxSize                               | byte[] (ảnh xem trước)          |
/// | `deleteSavedFiles`| -                                                          | {deleted} (số file đã xoá)      |
/// | `cancel`          | task                                                       | -                               |
///
/// Kotlin -> Dart: `progress` {task, fraction} trong lúc mã hoá / lưu.
/// Mã lỗi Kotlin (PlatformException.code): too_large, unreadable, bad_blob,
/// storage, cancelled, busy, no_activity, bad_args, failed.
class AndroidFilePlatform implements FilePlatform {
  AndroidFilePlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName) {
    try {
      _channel.setMethodCallHandler(_handleCall);
    } catch (_) {
      // Không có Flutter binding (kiểm thử Dart thuần): không nhận tiến độ.
    }
  }

  static const String channelName = 'haha/files';

  final MethodChannel _channel;

  /// Hàm nhận tiến độ của từng việc đang chạy, theo mã việc.
  final Map<String, void Function(double fraction)> _progress =
      <String, void Function(double fraction)>{};
  final Random _random = Random.secure();

  Future<Object?> _handleCall(MethodCall call) async {
    if (call.method == 'progress') {
      final args = call.arguments;
      if (args is Map) {
        final task = args['task'];
        final fraction = args['fraction'];
        if (task is String && fraction is num) _progress[task]?.call(fraction.toDouble());
      }
    }
    return null;
  }

  @override
  Future<PickedFile?> pickFile() async {
    final Map<Object?, Object?>? result;
    try {
      result = await _channel.invokeMapMethod<Object?, Object?>('pickFile');
    } on PlatformException catch (e) {
      throw _mapError(e);
    }
    if (result == null) return null;
    final uri = result['uri'];
    if (uri is! String) return null;
    final size = result['size'];
    return PickedFile(
      source: uri,
      name: result['name'] as String? ?? 'tep',
      size: size is int ? size : -1,
      mimeType: result['mime'] as String? ?? 'application/octet-stream',
    );
  }

  @override
  Future<String> blobDirectory() async {
    // Thư mục cache của app (/data/data/<app>/cache): riêng của Haha, không
    // sao lưu, Android có thể dọn khi thiếu chỗ.
    final cache = await getTemporaryDirectory();
    return '${cache.path}${Platform.pathSeparator}haha_files';
  }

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
    final result = await _run<Map<Object?, Object?>>(
      'encrypt',
      <String, Object?>{
        'source': source,
        'blobPath': blobPath,
        'key': key,
        'salt': salt,
        'noncePrefix': noncePrefix,
        'maxSize': maxPlainSize,
      },
      onProgress,
      cancel,
    );
    final sha = result['sha256'];
    final blobSize = result['blobSize'];
    final plainSize = result['plainSize'];
    if (sha is! String || blobSize is! int || plainSize is! int) {
      throw const FilePlatformException(FilePlatformError.failed, 'bad encrypt result');
    }
    return EncryptedFile(sha256Hex: sha, blobSize: blobSize, plainSize: plainSize);
  }

  @override
  Future<String> saveToDownloads({
    required String blobPath,
    required Uint8List key,
    required String fileName,
    required String mimeType,
    void Function(double fraction)? onProgress,
  }) async {
    final result = await _run<Map<Object?, Object?>>(
      'saveToDownloads',
      <String, Object?>{
        'blobPath': blobPath,
        'key': key,
        'fileName': fileName,
        'mimeType': mimeType,
      },
      onProgress,
      null,
    );
    return result['location'] as String? ?? 'Download/Haha/$fileName';
  }

  @override
  Future<void> decryptToFile({
    required String blobPath,
    required Uint8List key,
    required String outPath,
    void Function(double fraction)? onProgress,
  }) async {
    await _run<Object?>(
      'decryptToFile',
      <String, Object?>{'blobPath': blobPath, 'key': key, 'outPath': outPath},
      onProgress,
      null,
    );
  }

  @override
  Future<Uint8List> decryptToMemory({
    required String blobPath,
    required Uint8List key,
    required int maxPlainSize,
  }) {
    return _run<Uint8List>(
      'decryptToMemory',
      <String, Object?>{'blobPath': blobPath, 'key': key, 'maxSize': maxPlainSize},
      null,
      null,
    );
  }

  @override
  Future<int> deleteSavedFiles() async {
    final Map<Object?, Object?>? result;
    try {
      result = await _channel.invokeMapMethod<Object?, Object?>('deleteSavedFiles');
    } on PlatformException catch (e) {
      throw _mapError(e);
    } on MissingPluginException {
      throw const FilePlatformException(FilePlatformError.failed, 'no Android side');
    }
    final deleted = result?['deleted'];
    return deleted is int ? deleted : 0;
  }

  /// Chạy một việc dài bên Kotlin với mã việc riêng (để nhận tiến độ và huỷ).
  Future<T> _run<T>(
    String method,
    Map<String, Object?> args,
    void Function(double fraction)? onProgress,
    CancelSignal? cancel,
  ) async {
    final task = 'task-${_random.nextInt(1 << 32)}-${DateTime.now().microsecondsSinceEpoch}';
    if (onProgress != null) _progress[task] = onProgress;
    StreamSubscription<void>? cancelSub;
    if (cancel != null) {
      cancelSub = cancel.whenCancelled.asStream().listen((_) {
        unawaited(
          _channel.invokeMethod<void>('cancel', <String, Object?>{'task': task}).catchError((_) {}),
        );
      });
    }
    try {
      final result = await _channel.invokeMethod<T>(method, <String, Object?>{
        ...args,
        'task': task,
      });
      if (result == null) throw const FilePlatformException(FilePlatformError.failed, 'no result');
      return result;
    } on PlatformException catch (e) {
      throw _mapError(e);
    } on MissingPluginException {
      throw const FilePlatformException(FilePlatformError.failed, 'no Android side');
    } finally {
      _progress.remove(task);
      await cancelSub?.cancel();
    }
  }

  static FilePlatformException _mapError(PlatformException e) {
    final error = switch (e.code) {
      'too_large' => FilePlatformError.tooLarge,
      'unreadable' => FilePlatformError.unreadable,
      'bad_blob' => FilePlatformError.badBlob,
      'storage' => FilePlatformError.storage,
      'cancelled' => FilePlatformError.cancelled,
      _ => FilePlatformError.failed,
    };
    return FilePlatformException(error, e.message);
  }
}
