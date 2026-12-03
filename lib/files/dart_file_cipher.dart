import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;
import 'package:pointycastle/export.dart';

import 'haha_file_format.dart';
import '../l10n/l10n.dart';

/// Mã hoá/giải mã khối file Haha bằng Dart thuần (thư viện pointycastle).
///
/// Đây là BẢN THAM CHIẾU của định dạng trong [HahaFileFormat]:
/// * dùng trong kiểm thử (chạy được trên máy tính, không cần Android);
/// * dùng để sinh "vector kiểm thử" đối chiếu với bản Kotlin
///   (`android/.../HahaFileCipher.kt`), bảo đảm hai bản cho ra đúng từng byte.
///
/// Trên điện thoại, app dùng bản Kotlin vì AES-GCM của pointycastle chỉ đạt
/// khoảng 1 MB/giây (file 500 MB sẽ mất gần 10 phút), còn AES-GCM của
/// Android chạy bằng lệnh phần cứng nhanh hơn hàng trăm lần.
class DartFileCipher {
  DartFileCipher._();

  /// Mã hoá cả file trong bộ nhớ. Chỉ dùng cho dữ liệu nhỏ (kiểm thử).
  static Uint8List encryptBytes(
    Uint8List plain, {
    required Uint8List key,
    required Uint8List salt,
    required Uint8List noncePrefix,
    int chunkSize = HahaFileFormat.defaultChunkSize,
  }) {
    final header = HahaFileFormat.buildHeader(
      salt: salt,
      noncePrefix: noncePrefix,
      chunkSize: chunkSize,
    );
    final chunks = HahaFileFormat.chunkCount(plain.length, chunkSize: chunkSize);
    final out = BytesBuilder(copy: false)..add(header);
    for (var i = 0; i < chunks; i++) {
      final start = i * chunkSize;
      final end = start + chunkSize < plain.length ? start + chunkSize : plain.length;
      out.add(
        sealChunk(
          key,
          header,
          noncePrefix,
          i,
          last: i == chunks - 1,
          plain: Uint8List.sublistView(plain, start, end),
        ),
      );
    }
    return out.takeBytes();
  }

  /// Giải mã cả khối trong bộ nhớ. Ném [FormatException] khi khối hỏng, bị
  /// sửa, bị cắt cụt hoặc [key] sai.
  static Uint8List decryptBytes(Uint8List blob, {required Uint8List key}) {
    final header = HahaFileFormat.parseHeader(blob);
    final layout = _BlobLayout.of(blob.length, header.chunkSize);
    final out = BytesBuilder(copy: false);
    var offset = HahaFileFormat.headerLength;
    for (var i = 0; i < layout.chunks; i++) {
      final length = layout.sealedLengthOf(i);
      out.add(
        openChunk(
          key,
          header.bytes,
          header.noncePrefix,
          i,
          last: i == layout.chunks - 1,
          sealed: Uint8List.sublistView(blob, offset, offset + length),
        ),
      );
      offset += length;
    }
    return out.takeBytes();
  }

  /// Mã hoá file [sourcePath] thành khối [blobPath] theo từng đoạn (không đọc
  /// cả file vào bộ nhớ). Trả về mã băm SHA-256 và kích thước của khối.
  ///
  /// Ném [FileSystemException] khi file nguồn thay đổi kích thước trong lúc
  /// đọc (người dùng sửa file giữa chừng): khối như vậy không còn khớp với
  /// kích thước ghi trong tin nhắn.
  static Future<EncryptedBlobInfo> encryptFile({
    required String sourcePath,
    required String blobPath,
    required Uint8List key,
    required Uint8List salt,
    required Uint8List noncePrefix,
    int chunkSize = HahaFileFormat.defaultChunkSize,
    void Function(double fraction)? onProgress,
  }) async {
    final source = await File(sourcePath).open();
    final sink = File(blobPath).openWrite();
    // SHA-256 tính dần trong lúc ghi, để không phải đọc lại khối lần nữa.
    final digestSink = _DigestSink();
    final hasher = c.sha256.startChunkedConversion(digestSink);
    try {
      final plainSize = await source.length();
      final header = HahaFileFormat.buildHeader(
        salt: salt,
        noncePrefix: noncePrefix,
        chunkSize: chunkSize,
      );
      void write(List<int> bytes) {
        sink.add(bytes);
        hasher.add(bytes);
      }

      write(header);
      final chunks = HahaFileFormat.chunkCount(plainSize, chunkSize: chunkSize);
      var done = 0;
      for (var i = 0; i < chunks; i++) {
        final wanted = plainSize - done < chunkSize ? plainSize - done : chunkSize;
        final plain = await source.read(wanted);
        if (plain.length != wanted) {
          throw FileSystemException(l10n.theFileChangedWhileItWas, sourcePath);
        }
        write(sealChunk(key, header, noncePrefix, i, last: i == chunks - 1, plain: plain));
        done += wanted;
        onProgress?.call(plainSize == 0 ? 1 : done / plainSize);
        // Nhường lượt cho vòng lặp sự kiện giữa các đoạn.
        await Future<void>.delayed(Duration.zero);
      }
      if ((await source.read(1)).isNotEmpty) {
        throw FileSystemException(l10n.theFileChangedWhileItWas, sourcePath);
      }
      hasher.close();
      await sink.flush();
      return EncryptedBlobInfo(
        sha256Hex: digestSink.value.toString(),
        size: HahaFileFormat.encryptedSize(plainSize, chunkSize: chunkSize),
      );
    } finally {
      await source.close();
      await sink.close();
    }
  }

  /// Giải mã khối [blobPath] vào [outPath] theo từng đoạn. Khi lỗi, file đích
  /// dở dang bị xoá để không bao giờ để lại một file "nửa đúng nửa sai".
  /// Ném [FormatException] khi khối hỏng hoặc [key] sai.
  static Future<void> decryptFile({
    required String blobPath,
    required String outPath,
    required Uint8List key,
    void Function(double fraction)? onProgress,
  }) async {
    final blob = await File(blobPath).open();
    final outFile = File(outPath);
    final sink = outFile.openWrite();
    var ok = false;
    try {
      final blobSize = await blob.length();
      final header = HahaFileFormat.parseHeader(await blob.read(HahaFileFormat.headerLength));
      final layout = _BlobLayout.of(blobSize, header.chunkSize);
      for (var i = 0; i < layout.chunks; i++) {
        final sealed = await blob.read(layout.sealedLengthOf(i));
        sink.add(
          openChunk(
            key,
            header.bytes,
            header.noncePrefix,
            i,
            last: i == layout.chunks - 1,
            sealed: sealed,
          ),
        );
        onProgress?.call((i + 1) / layout.chunks);
        await Future<void>.delayed(Duration.zero);
      }
      await sink.flush();
      ok = true;
    } finally {
      await blob.close();
      await sink.close();
      if (!ok && await outFile.exists()) await outFile.delete();
    }
  }

  /// Mã hoá một đoạn: trả về bản mã + tag 16 byte.
  static Uint8List sealChunk(
    Uint8List key,
    Uint8List header,
    Uint8List noncePrefix,
    int index, {
    required bool last,
    required Uint8List plain,
  }) {
    return _gcm(
      true,
      key,
      header,
      HahaFileFormat.chunkNonce(noncePrefix, index, last: last),
    ).process(plain);
  }

  /// Giải mã một đoạn (bản mã + tag). Ném [FormatException] khi tag không
  /// khớp: khoá sai, dữ liệu bị sửa, sai vị trí đoạn hoặc sai cờ đoạn cuối.
  static Uint8List openChunk(
    Uint8List key,
    Uint8List header,
    Uint8List noncePrefix,
    int index, {
    required bool last,
    required Uint8List sealed,
  }) {
    if (sealed.length < HahaFileFormat.tagLength) {
      throw FormatException(l10n.theEncryptedFileWasCutShort);
    }
    try {
      return _gcm(
        false,
        key,
        header,
        HahaFileFormat.chunkNonce(noncePrefix, index, last: last),
      ).process(sealed);
    } on InvalidCipherTextException {
      throw FormatException(l10n.theEncryptedFileIsDamagedOr);
    }
  }

  static GCMBlockCipher _gcm(bool encrypt, Uint8List key, Uint8List aad, Uint8List nonce) {
    if (key.length != HahaFileFormat.keyLength) throw ArgumentError('File key must be 32 bytes');
    return GCMBlockCipher(AESEngine())
      ..init(encrypt, AEADParameters(KeyParameter(key), HahaFileFormat.tagLength * 8, nonce, aad));
  }
}

/// Kết quả mã hoá một file.
class EncryptedBlobInfo {
  const EncryptedBlobInfo({required this.sha256Hex, required this.size});

  /// SHA-256 của toàn bộ khối (hex chữ thường), gửi trong tag "x".
  final String sha256Hex;

  /// Kích thước khối (byte).
  final int size;
}

/// Cách chia một khối dài [blobSize] byte thành các đoạn: mọi đoạn trừ đoạn
/// cuối phải đủ (cỡ đoạn + 16) byte; đoạn cuối dài từ 16 đến (cỡ đoạn + 16).
class _BlobLayout {
  _BlobLayout._(this.chunks, this._full, this._lastLength);

  factory _BlobLayout.of(int blobSize, int chunkSize) {
    final body = blobSize - HahaFileFormat.headerLength;
    // Ít nhất một đoạn, và mỗi đoạn ít nhất có tag.
    if (body < HahaFileFormat.tagLength) throw FormatException(l10n.theEncryptedFileWasCutShort);
    final full = chunkSize + HahaFileFormat.tagLength;
    final chunks = (body + full - 1) ~/ full;
    final lastLength = body - (chunks - 1) * full;
    if (lastLength < HahaFileFormat.tagLength) {
      throw FormatException(l10n.theEncryptedFileWasCutShort);
    }
    return _BlobLayout._(chunks, full, lastLength);
  }

  final int chunks;
  final int _full;
  final int _lastLength;

  int sealedLengthOf(int index) => index == chunks - 1 ? _lastLength : _full;
}

/// Nhận kết quả của bộ băm SHA-256 chạy từng phần.
class _DigestSink implements Sink<c.Digest> {
  c.Digest? _value;

  c.Digest get value => _value!;

  @override
  void add(c.Digest data) => _value = data;

  @override
  void close() {}
}
