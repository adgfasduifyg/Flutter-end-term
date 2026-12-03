import 'dart:convert';

import '../l10n/l10n.dart';

/// Các kiểu dữ liệu của module 2 "chia sẻ file", từ module 7 gửi THẲNG giữa
/// hai máy (không còn dịch vụ lưu file trung gian nào).
///
/// Tóm tắt luồng (chi tiết ở docs/ARCHITECTURE.md, mục "Module 7"):
/// 1. Chỉ bạn bè (hai bên cùng xác nhận, module 6) mới gửi file cho nhau.
/// 2. Người gửi chọn file (tối đa [FileLimits.maxFileBytes]); app đổi tên
///    file thành giờ chọn "YYYYMMDDHHMMSS" cùng đuôi cũ
///    ([PickedFile.renamedAt]).
/// 3. File được mã hoá ngay trên máy bằng một khoá ngẫu nhiên mới
///    ([FileAttachment.fileKey], AES-256-GCM, xem
///    `lib/files/haha_file_format.dart`). Khoá này không bao giờ đi qua relay.
/// 4. Tin nhắn NIP-17 (rumor kind 15) báo cho người nhận: tên, kích thước,
///    mã băm SHA-256 của khối mã hoá, mã lần truyền, hạn 72 giờ.
/// 5. Khi cả hai app đang chạy (kể cả chạy nền), hai máy nối thẳng với nhau
///    bằng WebRTC (`lib/p2p/`), xác thực và thoả thuận khoá phiên đầu cuối,
///    rồi máy gửi đưa khoá file và khối mã hoá sang máy nhận. Không nối thẳng
///    được thì thử lại khi đổi mạng và mỗi 5 phút, trong 72 giờ.
/// 6. Khối nằm nguyên dạng mã hoá trong cache. Ảnh được giải mã vào bộ nhớ
///    để xem trước ([FileAttachment.isPreviewableImage]); file chỉ được giải
///    mã ra thư mục máy khi người dùng bấm "Lưu file về máy".

/// Giới hạn kích thước file.
class FileLimits {
  FileLimits._();

  /// No size limit chosen by the app since 26/11/2026 (was 500 MB): this is
  /// only the limit of the HAHAF v1 blob format, 2^32 chunks of 1 MiB
  /// (4 PiB). Space on the phone is the real limit (an encryption that runs
  /// out of space fails with "Không ghi được vào bộ nhớ máy").
  static const int maxFileBytes = 4503599627370496;

  /// Thông báo khi file quá lớn (hiện thẳng cho người dùng).
  static String get tooLargeMessage => l10n.fileTooLarge;

  /// Ảnh lớn hơn mức này không được xem trước (ảnh giải mã nằm trong bộ
  /// nhớ RAM); vẫn lưu về máy được như mọi file.
  static const int maxPreviewBytes = 25 * 1000 * 1000;
}

/// Đuôi các loại ảnh Flutter tự vẽ được (GIF và WebP động vẫn chuyển động).
const Set<String> previewableImageExtensions = <String>{'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'};

/// 26/11/2026: videos the Android player (ExoPlayer) plays in the chat.
const Set<String> playableVideoExtensions = <String>{
  'mp4',
  'm4v',
  'mov',
  '3gp',
  'webm',
  'mkv',
  'ts',
};

/// 26/11/2026: audio files played in the chat.
const Set<String> playableAudioExtensions = <String>{
  'mp3',
  'm4a',
  'aac',
  'ogg',
  'oga',
  'opus',
  'wav',
  'flac',
  'amr',
  '3ga',
  'mid',
  'midi',
};

/// What a file is, for its bubble and player.
enum MediaKind { image, video, audio, other }

/// Đuôi file (chữ thường, không có dấu chấm) của [fileName]; null khi không
/// có hoặc không hợp lệ (chỉ nhận chữ và số, tối đa 10 ký tự).
String? fileExtensionOf(String fileName) {
  final base = fileName.split(RegExp(r'[/\\]')).last;
  final dot = base.lastIndexOf('.');
  // ".bashrc": tên bắt đầu bằng dấu chấm, không phải đuôi.
  if (dot <= 0 || dot == base.length - 1) return null;
  final ext = base.substring(dot + 1).toLowerCase();
  return RegExp(r'^[a-z0-9]{1,10}$').hasMatch(ext) ? ext : null;
}

/// Đuôi file đoán từ loại MIME, khi tên file không có đuôi.
const Map<String, String> _extensionForMime = <String, String>{
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/gif': 'gif',
  'image/webp': 'webp',
  'image/bmp': 'bmp',
  'image/heic': 'heic',
  'video/mp4': 'mp4',
  'video/quicktime': 'mov',
  'video/webm': 'webm',
  'video/3gpp': '3gp',
  'video/x-matroska': 'mkv',
  'audio/mpeg': 'mp3',
  'audio/mp4': 'm4a',
  'audio/aac': 'aac',
  'audio/ogg': 'ogg',
  'audio/opus': 'opus',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/flac': 'flac',
  'audio/amr': 'amr',
  'application/pdf': 'pdf',
  'application/zip': 'zip',
  'text/plain': 'txt',
};

/// Tên file mới theo giờ [time] (giờ của máy, dạng 24 giờ):
/// "YYYYMMDDHHMMSS" cùng đuôi của [originalName] (viết thường), ví dụ
/// "IMG_1234.JPG" chọn lúc 14:05:09 ngày 30/10/2026 thành
/// "20261030140509.jpg". Tên không có đuôi thì đoán đuôi từ [mimeType];
/// không đoán được thì không có đuôi.
String timestampFileName(DateTime time, String originalName, {String? mimeType}) {
  String two(int v) => v.toString().padLeft(2, '0');
  final stamp =
      '${time.year.toString().padLeft(4, '0')}${two(time.month)}${two(time.day)}'
      '${two(time.hour)}${two(time.minute)}${two(time.second)}';
  final ext =
      fileExtensionOf(originalName) ??
      _extensionForMime[mimeType?.toLowerCase().split(';').first.trim()];
  return ext == null ? stamp : '$stamp.$ext';
}

/// Cách sinh khoá mã hoá file. Ghi vào tag "haha_file_key" của tin nhắn để
/// sau này có thể đổi cách mà app cũ vẫn nhận ra file nó không mở được.
class FileKeySchemes {
  FileKeySchemes._();

  /// Khoá file = HKDF-SHA256(khoá hội thoại NIP-44, muối của file,
  /// "haha-file-v1"). Khoá hội thoại = ECDH(khoá riêng tư người gửi,
  /// khoá công khai người nhận), giống hệt tin nhắn NIP-44.
  static const String ecdhHkdfV1 = 'ecdh-hkdf-v1';

  /// Module 7: khoá file = HKDF-SHA256([FileAttachment.fileKey] (32 byte
  /// ngẫu nhiên mới cho mỗi file), muối của file, "haha-file-p2p-v1"). Khoá
  /// ngẫu nhiên chỉ đi qua kết nối thẳng, đã mã hoá bằng khoá phiên đầu cuối
  /// (`lib/p2p/p2p_session_crypto.dart`); relay không bao giờ thấy nó.
  static const String p2pV1 = 'p2p-v1';
}

/// Module 7: giữ bản chờ gửi trong máy người gửi chừng này. Quá hạn mà người
/// nhận chưa mở Haha lần nào thì file hết hạn ở cả hai bên.
const Duration directTransferLifetime = Duration(hours: 72);

/// Một link tải khối mã hoá trên một dịch vụ lưu file, kèm hạn của nó. Chỉ
/// còn trong tin nhắn file cũ (trước module 7) đã lưu trong máy.
class FileLink {
  const FileLink(this.url, {this.expiresAt});

  final String url;

  /// Thời điểm dịch vụ xoá file. Null khi không biết.
  final DateTime? expiresAt;

  /// Link đã quá hạn tại thời điểm [now] chưa.
  bool isExpiredAt(DateTime now) {
    final expires = expiresAt;
    return expires != null && !now.isBefore(expires);
  }

  /// Hạn chung của nhiều link: file còn tải được tới khi link sống lâu nhất
  /// hết hạn. Null khi không có link nào hoặc có link không rõ hạn.
  static DateTime? latestExpiry(List<FileLink> links) {
    if (links.isEmpty) return null;
    DateTime? latest;
    for (final link in links) {
      final expires = link.expiresAt;
      if (expires == null) return null;
      if (latest == null || expires.isAfter(latest)) latest = expires;
    }
    return latest;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'url': url,
    if (expiresAt != null) 'expiresAt': expiresAt!.millisecondsSinceEpoch,
  };

  /// Null khi [json] không phải một link hợp lệ.
  static FileLink? fromJson(Object? json) {
    if (json is! Map) return null;
    final url = json['url'];
    final expires = json['expiresAt'];
    if (url is! String || url.isEmpty) return null;
    return FileLink(
      url,
      expiresAt: expires is int ? DateTime.fromMillisecondsSinceEpoch(expires) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FileLink && other.url == url && other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(url, expiresAt);

  @override
  String toString() => 'FileLink($url, $expiresAt)';
}

/// Thông tin của một file đính kèm, đi kèm tin nhắn.
///
/// Trên máy, đối tượng này được đổi thành JSON ([toJsonString]) rồi mã hoá
/// AES-256-GCM trước khi lưu vào Isar (giống nội dung tin nhắn chữ), nên tên
/// file, link và hạn không bao giờ nằm dạng rõ trong cơ sở dữ liệu.
class FileAttachment {
  const FileAttachment({
    required this.fileName,
    required this.size,
    required this.mimeType,
    this.url,
    this.blobSha256,
    this.blobSize,
    this.expiresAt,
    this.keyScheme = FileKeySchemes.ecdhHkdfV1,
    this._links = const <FileLink>[],
    this.transferId,
    this.fileKey,
  });

  /// Tên file gốc (chỉ có trong tin nhắn đã mã hoá, không gửi lên dịch vụ
  /// lưu file).
  final String fileName;

  /// Kích thước file gốc, tính bằng byte.
  final int size;

  /// Loại file (MIME), ví dụ "application/pdf". Dùng để chọn biểu tượng và
  /// để Android biết loại file khi lưu vào thư mục Download.
  final String mimeType;

  /// Link tải chính (link đầu trong [links]); đây cũng là nội dung chữ của
  /// tin nhắn file. Null khi file đang được mã hoá hoặc tải lên (tin nhắn
  /// chưa được gửi đi).
  final String? url;

  final List<FileLink> _links;

  /// Tin nhắn file cũ (trước module 7): mọi link tải của khối trên các dịch
  /// vụ lưu file. Tin nhắn cũ hơn nữa (một link) thì đây là [url] với hạn
  /// [expiresAt]. File gửi thẳng không có link nào.
  List<FileLink> get links {
    if (_links.isNotEmpty) return _links;
    final only = url;
    return only == null ? const <FileLink>[] : <FileLink>[FileLink(only, expiresAt: expiresAt)];
  }

  /// SHA-256 (hex chữ thường) của khối mã hoá. Người nhận kiểm tra mã băm
  /// này sau khi tải về, trước khi giải mã.
  final String? blobSha256;

  /// Kích thước khối mã hoá (byte). Tính được từ [size] nên không gửi đi;
  /// người nhận tự tính lại để chặn máy chủ gửi về dữ liệu dài bất thường.
  final int? blobSize;

  /// Thời điểm file không còn tải được: hạn của link sống lâu nhất (mỗi
  /// dịch vụ báo hạn của mình trong JSON trả về).
  final DateTime? expiresAt;

  /// Cách sinh khoá, xem [FileKeySchemes].
  final String keyScheme;

  /// Module 7: mã của lần truyền thẳng (32 ký tự hex ngẫu nhiên), có trong
  /// tin nhắn kind 15 để hai máy nhận ra nhau khi nối thẳng.
  final String? transferId;

  /// Module 7: khoá ngẫu nhiên của file (64 ký tự hex). Chỉ lưu trên hai máy
  /// (đã mã hoá trong Isar), KHÔNG BAO GIỜ nằm trong tin nhắn gửi qua relay.
  /// Bên nhận chỉ có nó sau khi nhận xong khối qua kết nối thẳng.
  final String? fileKey;

  /// Module 7: file gửi thẳng giữa hai máy (không qua dịch vụ trung gian).
  bool get isDirect => keyScheme == FileKeySchemes.p2pV1;

  /// File đã quá hạn tại thời điểm [now] chưa.
  bool isExpiredAt(DateTime now) {
    final expires = expiresAt;
    return expires != null && !now.isBefore(expires);
  }

  /// Ảnh xem trước được ngay trong khung chat: JPEG, PNG, GIF, WebP, BMP
  /// (theo đuôi tên file hoặc loại MIME), không lớn hơn
  /// [FileLimits.maxPreviewBytes].
  bool get isPreviewableImage {
    if (size <= 0 || size > FileLimits.maxPreviewBytes) return false;
    final ext = fileExtensionOf(fileName);
    if (ext != null && previewableImageExtensions.contains(ext)) return true;
    final mime = mimeType.toLowerCase();
    return mime.startsWith('image/') &&
        previewableImageExtensions.contains(mime.substring(6).split(';').first.trim());
  }

  /// 26/11/2026: picture, video, audio or another file, from the extension
  /// of the file name, else the MIME type.
  MediaKind get mediaKind {
    final ext = fileExtensionOf(fileName);
    if (ext != null) {
      if (previewableImageExtensions.contains(ext)) return MediaKind.image;
      if (playableVideoExtensions.contains(ext)) return MediaKind.video;
      if (playableAudioExtensions.contains(ext)) return MediaKind.audio;
    }
    final mime = mimeType.toLowerCase();
    if (mime.startsWith('image/')) return MediaKind.image;
    if (mime.startsWith('video/')) return MediaKind.video;
    if (mime.startsWith('audio/')) return MediaKind.audio;
    return MediaKind.other;
  }

  /// A video or audio file the in-app player opens.
  bool get isPlayable => mediaKind == MediaKind.video || mediaKind == MediaKind.audio;

  /// Đổi [url] hoặc [expiresAt] thì bản mới chỉ còn một link (link đó).
  FileAttachment copyWith({
    String? url,
    String? blobSha256,
    int? blobSize,
    DateTime? expiresAt,
    String? transferId,
    String? fileKey,
  }) {
    final singleLink = url != null || expiresAt != null;
    return FileAttachment(
      fileName: fileName,
      size: size,
      mimeType: mimeType,
      url: url ?? this.url,
      blobSha256: blobSha256 ?? this.blobSha256,
      blobSize: blobSize ?? this.blobSize,
      expiresAt: expiresAt ?? this.expiresAt,
      keyScheme: keyScheme,
      links: singleLink ? const <FileLink>[] : _links,
      transferId: transferId ?? this.transferId,
      fileKey: fileKey ?? this.fileKey,
    );
  }

  /// Tạo bản đính kèm có các link [links] (link đầu là link chính): [url] là
  /// link đầu, [expiresAt] là hạn chung ([FileLink.latestExpiry]).
  FileAttachment withLinks(List<FileLink> links) {
    if (links.isEmpty) throw ArgumentError('No links');
    return FileAttachment(
      fileName: fileName,
      size: size,
      mimeType: mimeType,
      url: links.first.url,
      blobSha256: blobSha256,
      blobSize: blobSize,
      expiresAt: FileLink.latestExpiry(links),
      keyScheme: keyScheme,
      links: List<FileLink>.unmodifiable(links),
      transferId: transferId,
      fileKey: fileKey,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'name': fileName,
    'size': size,
    'mime': mimeType,
    if (url != null) 'url': url,
    if (blobSha256 != null) 'x': blobSha256,
    if (blobSize != null) 'blobSize': blobSize,
    if (expiresAt != null) 'expiresAt': expiresAt!.millisecondsSinceEpoch,
    'key': keyScheme,
    // Một link thì [url] và [expiresAt] đã đủ (giống bản ghi cũ).
    if (_links.length > 1) 'links': <Object?>[for (final link in _links) link.toJson()],
    if (transferId != null) 'tid': transferId,
    if (fileKey != null) 'fk': fileKey,
  };

  String toJsonString() => jsonEncode(toJson());

  /// Đọc lại JSON do [toJson] tạo. Ném [FormatException] khi thiếu trường bắt
  /// buộc (dữ liệu hỏng): nơi gọi hiển thị tin nhắn là "không đọc được".
  static FileAttachment fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final size = json['size'];
    final mime = json['mime'];
    if (name is! String || size is! int || mime is! String) {
      throw FormatException(l10n.invalidFileInformation);
    }
    // Trường không bắt buộc sai kiểu thì coi như không có.
    T? optional<T>(String key) {
      final value = json[key];
      return value is T ? value : null;
    }

    final expires = optional<int>('expiresAt');
    final rawLinks = optional<List<Object?>>('links');
    return FileAttachment(
      fileName: name,
      size: size,
      mimeType: mime,
      url: optional<String>('url'),
      blobSha256: optional<String>('x'),
      blobSize: optional<int>('blobSize'),
      expiresAt: expires == null ? null : DateTime.fromMillisecondsSinceEpoch(expires),
      keyScheme: optional<String>('key') ?? FileKeySchemes.ecdhHkdfV1,
      links: <FileLink>[for (final raw in rawLinks ?? const <Object?>[]) ?FileLink.fromJson(raw)],
      transferId: optional<String>('tid'),
      fileKey: optional<String>('fk'),
    );
  }

  static FileAttachment fromJsonString(String text) {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw FormatException(l10n.invalidFileInformation);
    }
    return fromJson(decoded);
  }
}

/// Trạng thái truyền file của một tin nhắn, lưu trong Isar theo số thứ tự
/// (ordinal): CHỈ được thêm giá trị mới vào cuối, không đổi thứ tự.
///
/// Tiến độ phần trăm không lưu ở đây mà nằm trong bộ nhớ
/// (`FileTransferService.progress`), vì nó thay đổi liên tục.
enum FileState {
  /// Tin nhắn chữ bình thường (không có file).
  none,

  // --- Bên gửi ---

  /// Đang mã hoá (đồng hồ trên tin nhắn).
  preparing,

  /// Mã hoá thất bại (hoặc app bị tắt giữa chừng). Tin nhắn có dấu đỏ và nút
  /// "Gửi lại".
  uploadFailed,

  /// Đã mã hoá xong và đã tạo tin nhắn kind 15. Từ đây tin nhắn đi theo đúng
  /// luồng tin chữ: 1 tích, 2 tích, quá 30 giây thì báo lỗi. Máy giữ khối,
  /// chờ nối thẳng với máy người nhận (tối đa [directTransferLifetime]).
  uploaded,

  // --- Bên nhận ---

  /// Tin đã đến, khối mã hoá chưa nhận được: chờ nối thẳng với máy người gửi.
  waiting,

  /// Đã nhận khối mã hoá vào cache và kiểm tra SHA-256 xong.
  downloaded,

  /// Nhận lỗi. App tự thử lại khi kết nối lại và mỗi 5 phút.
  downloadFailed,

  /// Quá 72 giờ mà hai máy chưa nối thẳng được: người gửi thôi giữ file chờ.
  expired,

  /// Khối nhận được sai kích thước hoặc sai mã băm: có thể đã bị thay đổi.
  corrupted,

  /// Tin nhắn file mà Haha không xử lý được (không link nào thuộc dịch vụ
  /// Haha dùng, thiếu thông tin, hoặc do app khác gửi theo cách mã hoá khác).
  /// Từ module 7 cũng là file cũ gửi qua dịch vụ lưu file chưa kịp tải về
  /// (Haha không còn tải từ dịch vụ trung gian nào).
  unsupported,

  // --- Module 7: gửi thẳng ---

  /// Bên gửi: máy người nhận đã nhận đủ khối và kiểm tra mã băm xong.
  transferred,

  /// Bên nhận: file của người chưa là bạn bè (module 6). Không bao giờ tải.
  notFriends,
}

/// Bước đang chạy của một lần truyền file (chỉ dùng để hiển thị, không lưu).
enum FileStep {
  /// Đang mã hoá file trên máy người gửi.
  encrypting,

  /// Module 7: đang gửi khối mã hoá thẳng sang máy người nhận.
  uploading,

  /// Module 7: đang nhận khối mã hoá thẳng từ máy người gửi vào cache.
  downloading,

  /// Đang giải mã vào thư mục Download của điện thoại.
  saving,

  /// Module 7: đang nối thẳng tới máy bên kia (WebRTC, xác thực khoá phiên).
  connecting,

  /// Module 7: bên nhận đang kiểm tra mã băm của khối vừa nhận.
  verifying,
}

/// Module 7: vì sao một file gửi thẳng đang phải chờ (chỉ để hiển thị).
enum DirectTransferIssue {
  /// Hai máy chưa nối thẳng được (mạng chặn kết nối thẳng); Haha thử lại khi
  /// đổi mạng và mỗi 5 phút.
  noDirectRoute,

  /// "Mạng Tor" đang bật: gửi hoặc nhận thẳng sẽ để máy bên kia thấy địa
  /// chỉ IP, nên Haha hỏi trước (nút "Vẫn gửi thẳng" / "Vẫn nhận thẳng").
  needsApprovalTor,

  /// Lần truyền gần nhất bị ngắt giữa chừng; Haha nối lại và gửi tiếp từ
  /// chỗ đã nhận.
  interrupted,
}

/// Tiến độ hiện tại của một tin nhắn file.
class FileProgress {
  const FileProgress(this.step, this.fraction);

  final FileStep step;

  /// Từ 0 đến 1. Có thể là 0 trong lúc chưa biết tổng dung lượng.
  final double fraction;

  /// Phần trăm đã làm, làm tròn xuống (0..100).
  int get percent => (fraction.clamp(0, 1) * 100).floor();

  @override
  bool operator ==(Object other) =>
      other is FileProgress && other.step == step && other.percent == percent;

  @override
  int get hashCode => Object.hash(step, percent);
}

/// File người dùng vừa chọn trong trình chọn file của Android.
class PickedFile {
  const PickedFile({
    required this.source,
    required this.name,
    required this.size,
    required this.mimeType,
  });

  /// Địa chỉ để đọc file: một content:// URI của Android, hoặc đường dẫn
  /// file (trong kiểm thử). Không lưu vào cơ sở dữ liệu.
  final String source;
  final String name;

  /// Kích thước (byte) do Android báo. -1 khi Android không biết.
  final int size;
  final String mimeType;

  bool get tooLarge => size > FileLimits.maxFileBytes;

  /// Bản sao mang tên theo giờ chọn file ([timestampFileName]). Tên thật
  /// của file không bao giờ rời khỏi máy người gửi, kể cả trong tin nhắn đã
  /// mã hoá.
  PickedFile renamedAt(DateTime time) => PickedFile(
    source: source,
    name: timestampFileName(time, name, mimeType: mimeType),
    size: size,
    mimeType: mimeType,
  );
}

/// Lỗi có thông điệp tiếng Việt để hiện thẳng cho người dùng.
class FileTransferException implements Exception {
  const FileTransferException(this.message);

  final String message;

  @override
  String toString() => message;
}
