import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../nostr/crypto/nip44.dart';
import '../l10n/l10n.dart';

/// Định dạng "khối mã hoá" (blob) của một file Haha, phiên bản 1.
///
/// Đây là thứ DUY NHẤT rời khỏi máy người gửi (module 7: đi thẳng sang máy
/// người nhận qua kết nối đã mã hoá đầu cuối): một dãy byte ngẫu nhiên, không
/// lộ tên, loại hay nội dung file.
///
/// ```text
/// ┌──────────────────────── Đầu khối (header), 49 byte ────────────────────────┐
/// │ "HAHAF" (5) │ phiên bản = 1 (1) │ cỡ đoạn, u32 big-endian (4) │ muối (32) │ tiền tố nonce (7) │
/// └────────────────────────────────────────────────────────────────────────────┘
/// ┌─ đoạn 0 ─────────────────────┐┌─ đoạn 1 ──────┐     ┌─ đoạn cuối ──────────┐
/// │ bản mã (cỡ đoạn) │ tag (16)   ││ ...           │ ... │ bản mã (≤ cỡ đoạn) │ tag │
/// └──────────────────────────────┘└───────────────┘     └──────────────────────┘
/// ```
///
/// * File gốc được cắt thành các đoạn [defaultChunkSize] (1 MiB); đoạn cuối có
///   thể ngắn hơn. File rỗng vẫn có đúng 1 đoạn (chỉ gồm tag 16 byte).
/// * Mỗi đoạn được mã hoá riêng bằng AES-256-GCM (mã hoá có xác thực): sửa
///   một byte bất kỳ thì việc giải mã báo lỗi, không ra dữ liệu sai.
/// * Nonce 12 byte của đoạn thứ i = tiền tố nonce (7) | i (u32 big-endian, 4)
///   | cờ "đoạn cuối" (1 byte: 1 nếu là đoạn cuối, 0 nếu không). Nhờ số thứ tự
///   và cờ cuối, kẻ xấu không thể đảo thứ tự, bỏ bớt đoạn hay cắt cụt file.
/// * Dữ liệu xác thực kèm (AAD) của mọi đoạn = toàn bộ 49 byte đầu khối, nên
///   không thể đổi muối, tiền tố hay cỡ đoạn mà không bị phát hiện.
///
/// Khoá của file KHÔNG nằm trong khối: hai bên tự tính ra bằng [deriveFileKey]
/// (xem giải thích ở đó). Mã Kotlin `HahaFileCipher.kt` dùng đúng định dạng
/// này để mã hoá/giải mã file thật (nhanh hơn nhiều so với Dart thuần); bản
/// Dart (`dart_file_cipher.dart`) dùng để kiểm thử và đối chiếu.
class HahaFileFormat {
  HahaFileFormat._();

  /// 5 byte đầu của mọi khối: chữ "HAHAF" (Haha File) theo mã ASCII.
  static const List<int> magic = <int>[0x48, 0x41, 0x48, 0x41, 0x46];

  /// Phiên bản định dạng. Đổi định dạng thì tăng số này; app cũ sẽ từ chối
  /// khối mới thay vì giải mã sai.
  static const int version = 1;

  /// Cỡ đoạn Haha luôn dùng khi mã hoá: 1 MiB. Vừa đủ nhỏ để không tốn bộ nhớ
  /// trên máy yếu, vừa đủ lớn để phần tag (16 byte/đoạn) gần như không đáng kể.
  static const int defaultChunkSize = 1 << 20;

  /// Cỡ đoạn nhỏ nhất/lớn nhất chấp nhận khi ĐỌC đầu khối. Giới hạn trên chặn
  /// một khối giả mạo bắt máy cấp phát bộ nhớ quá lớn.
  static const int minChunkSize = 16;
  static const int maxChunkSize = 8 << 20;

  static const int magicLength = 5;
  static const int saltLength = 32;
  static const int noncePrefixLength = 7;
  static const int nonceLength = 12;
  static const int tagLength = 16;
  static const int keyLength = 32;

  /// 5 (magic) + 1 (phiên bản) + 4 (cỡ đoạn) + 32 (muối) + 7 (tiền tố nonce).
  static const int headerLength = magicLength + 1 + 4 + saltLength + noncePrefixLength;

  /// Chuỗi "info" của HKDF, gắn khoá với đúng mục đích "mã hoá file Haha v1"
  /// để cùng khoá hội thoại không bao giờ cho ra cùng khoá ở chỗ khác.
  static const String hkdfInfo = 'haha-file-v1';

  /// Số đoạn của một file [plainSize] byte (ít nhất 1, kể cả file rỗng).
  static int chunkCount(int plainSize, {int chunkSize = defaultChunkSize}) {
    if (plainSize < 0) throw ArgumentError.value(plainSize, 'plainSize');
    if (plainSize == 0) return 1;
    return (plainSize + chunkSize - 1) ~/ chunkSize;
  }

  /// Kích thước chính xác của khối mã hoá cho một file [plainSize] byte.
  /// Người nhận dùng số này để kiểm tra khối tải về (không dài hơn, không
  /// ngắn hơn), và để dừng tải ngay khi máy chủ gửi về quá nhiều.
  static int encryptedSize(int plainSize, {int chunkSize = defaultChunkSize}) {
    return headerLength + plainSize + tagLength * chunkCount(plainSize, chunkSize: chunkSize);
  }

  /// Tạo 49 byte đầu khối. [salt] và [noncePrefix] phải là số ngẫu nhiên mới
  /// cho mỗi file (xem [randomSalt], [randomNoncePrefix]).
  static Uint8List buildHeader({
    required Uint8List salt,
    required Uint8List noncePrefix,
    int chunkSize = defaultChunkSize,
  }) {
    if (salt.length != saltLength) throw ArgumentError('Salt must be $saltLength bytes');
    if (noncePrefix.length != noncePrefixLength) {
      throw ArgumentError('Nonce prefix must be $noncePrefixLength bytes');
    }
    _checkChunkSize(chunkSize, ArgumentError.new);
    final header = Uint8List(headerLength);
    header.setRange(0, magicLength, magic);
    header[magicLength] = version;
    ByteData.sublistView(header).setUint32(magicLength + 1, chunkSize, Endian.big);
    header.setRange(10, 10 + saltLength, salt);
    header.setRange(10 + saltLength, headerLength, noncePrefix);
    return header;
  }

  /// Đọc đầu khối. Ném [FormatException] khi không phải khối Haha, sai phiên
  /// bản hoặc cỡ đoạn vô lý.
  static HahaFileHeader parseHeader(List<int> bytes) {
    if (bytes.length < headerLength) throw FormatException(l10n.theEncryptedFileIsTooShort);
    for (var i = 0; i < magicLength; i++) {
      if (bytes[i] != magic[i]) throw FormatException(l10n.notAHahaFile);
    }
    if (bytes[magicLength] != version) {
      throw FormatException(l10n.unsupportedFileVersion(bytes[magicLength]));
    }
    final raw = Uint8List.fromList(bytes.sublist(0, headerLength));
    final chunkSize = ByteData.sublistView(raw).getUint32(magicLength + 1, Endian.big);
    _checkChunkSize(chunkSize, (String m) => FormatException(m));
    return HahaFileHeader._(
      raw,
      chunkSize,
      Uint8List.sublistView(raw, 10, 10 + saltLength),
      Uint8List.sublistView(raw, 10 + saltLength, headerLength),
    );
  }

  /// Nonce 12 byte của đoạn [index] (đếm từ 0). [last] = đây là đoạn cuối.
  static Uint8List chunkNonce(Uint8List noncePrefix, int index, {required bool last}) {
    if (noncePrefix.length != noncePrefixLength) {
      throw ArgumentError('Nonce prefix must be $noncePrefixLength bytes');
    }
    if (index < 0 || index > 0xFFFFFFFF) throw ArgumentError.value(index, 'index');
    final nonce = Uint8List(nonceLength);
    nonce.setRange(0, noncePrefixLength, noncePrefix);
    ByteData.sublistView(nonce).setUint32(noncePrefixLength, index, Endian.big);
    nonce[nonceLength - 1] = last ? 1 : 0;
    return nonce;
  }

  /// Khoá AES-256 của một file.
  ///
  /// khoá file = HKDF-SHA256(
  ///   IKM  = khoá hội thoại NIP-44 giữa người gửi và người nhận,
  ///   muối = 32 byte ngẫu nhiên trong đầu khối,
  ///   info = "haha-file-v1", độ dài 32 byte)
  ///
  /// Khoá hội thoại ([Nip44.conversationKey]) đến từ ECDH trên secp256k1:
  /// người gửi dùng KHOÁ RIÊNG TƯ của mình + khoá công khai người nhận, người
  /// nhận dùng khoá riêng tư của họ + khoá công khai người gửi, và hai bên ra
  /// cùng một số. Đây chính là yêu cầu "mã hoá bằng khoá riêng tư của người
  /// gửi": không ai khác (kể cả dịch vụ lưu file) tính lại được khoá này. Muối mới cho
  /// mỗi file nên mỗi file có một khoá riêng, lộ một file không lộ file khác.
  static Uint8List deriveFileKey(Uint8List conversationKey, Uint8List salt) {
    if (conversationKey.length != 32) throw ArgumentError('Conversation key must be 32 bytes');
    if (salt.length != saltLength) throw ArgumentError('Salt must be $saltLength bytes');
    // HKDF bước 1 (extract): PRK = HMAC-SHA256(muối, IKM).
    final prk = Hmac(sha256, salt).convert(conversationKey).bytes;
    // HKDF bước 2 (expand) với L = 32 = đúng một khối SHA-256:
    // T(1) = HMAC-SHA256(PRK, info | 0x01).
    final okm = Hmac(sha256, prk).convert(<int>[...utf8.encode(hkdfInfo), 1]).bytes;
    return Uint8List.fromList(okm);
  }

  /// Module 7: info HKDF của file gửi thẳng.
  static const String directHkdfInfo = 'haha-file-p2p-v1';

  /// Module 7: khoá file của một file gửi thẳng =
  /// HKDF-SHA256(IKM = [fileKey] (32 byte ngẫu nhiên mới cho mỗi file), muối
  /// = 32 byte trong đầu khối, info = "haha-file-p2p-v1", 32 byte).
  /// [fileKey] chỉ đi qua kết nối thẳng giữa hai máy (đã bọc bằng khoá phiên
  /// đầu cuối), không bao giờ qua relay.
  static Uint8List deriveDirectFileKey(Uint8List fileKey, Uint8List salt) {
    if (fileKey.length != 32) throw ArgumentError('File key must be 32 bytes');
    if (salt.length != saltLength) throw ArgumentError('Salt must be $saltLength bytes');
    final prk = Hmac(sha256, salt).convert(fileKey).bytes;
    final okm = Hmac(sha256, prk).convert(<int>[...utf8.encode(directHkdfInfo), 1]).bytes;
    return Uint8List.fromList(okm);
  }

  /// Module 7: 32 byte ngẫu nhiên an toàn làm khoá cho một file gửi thẳng.
  static Uint8List randomFileKey([Random? random]) => _randomBytes(32, random);

  /// Tiện ích: khoá file giữa khoá riêng tư [privateKeyHex] của mình và khoá
  /// công khai [peerPublicKeyHex] của người kia. Ném [ArgumentError] khi khoá
  /// không hợp lệ.
  static Uint8List deriveFileKeyFor(String privateKeyHex, String peerPublicKeyHex, Uint8List salt) {
    return deriveFileKey(Nip44.conversationKey(privateKeyHex, peerPublicKeyHex), salt);
  }

  /// 32 byte ngẫu nhiên an toàn (Random.secure) làm muối cho một file mới.
  static Uint8List randomSalt([Random? random]) => _randomBytes(saltLength, random);

  /// 7 byte ngẫu nhiên an toàn làm tiền tố nonce cho một file mới.
  static Uint8List randomNoncePrefix([Random? random]) => _randomBytes(noncePrefixLength, random);

  static Uint8List _randomBytes(int length, Random? random) {
    final r = random ?? Random.secure();
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = r.nextInt(256);
    }
    return out;
  }

  static void _checkChunkSize(int chunkSize, Object Function(String) error) {
    if (chunkSize < minChunkSize || chunkSize > maxChunkSize) {
      throw error(l10n.invalidChunkSize(chunkSize));
    }
  }
}

/// Đầu khối đã đọc được bằng [HahaFileFormat.parseHeader].
class HahaFileHeader {
  HahaFileHeader._(this.bytes, this.chunkSize, this.salt, this.noncePrefix);

  /// 49 byte gốc; cũng là AAD của mọi đoạn.
  final Uint8List bytes;
  final int chunkSize;
  final Uint8List salt;
  final Uint8List noncePrefix;
}
