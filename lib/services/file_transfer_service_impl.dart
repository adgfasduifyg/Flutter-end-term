import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../domain/file_models.dart';
import '../domain/services.dart';
import '../files/file_message_store.dart';
import '../files/file_platform.dart';
import '../files/haha_file_format.dart';
import '../messaging/file_message_codec.dart';
import '../nostr/crypto/hex.dart';
import '../nostr/keys.dart';
import '../p2p/direct_transfer_engine.dart';
import '../p2p/peer_link.dart';
import '../p2p/signal_channel.dart';
import '../l10n/l10n.dart';

/// Module 2 + 7: chia sẻ file, gửi THẲNG giữa hai máy (xem
/// [FileTransferService]). Không còn dịch vụ lưu file trung gian nào.
///
/// GỬI (mỗi lần một file, theo thứ tự):
/// 0. Chỉ gửi cho bạn bè (module 6). [pickFile] đổi tên file người dùng
///    chọn thành giờ chọn "YYYYMMDDHHMMSS" cùng đuôi cũ
///    ([PickedFile.renamedAt]): tên thật không rời khỏi máy.
/// 1. [sendFile] tạo ngay một tin nhắn nháp "đang chuẩn bị" (id tạm
///    "local-...") để bong bóng hiện liền trong cuộc trò chuyện.
/// 2. Sinh khoá file ngẫu nhiên 32 byte, muối và tiền tố nonce ngẫu nhiên;
///    nhờ [FilePlatform] (Kotlin) mã hoá file thành khối `<sha256>.blob`
///    trong cache ([HahaFileFormat.deriveDirectFileKey]).
/// 3. Gửi tin nhắn NIP-17 kind 15 qua [MessagingService.sendFile] (tên, kích
///    thước, mã băm, mã lần truyền, hạn 72 giờ; KHÔNG có khoá): từ đây tin
///    nhắn đi đúng luồng tin nhắn chữ (1 tích, 2 tích, lỗi sau 30 giây, gửi
///    lại).
/// 4. [DirectTransferEngine] đưa khối sang máy người nhận khi hai app cùng
///    chạy (kể cả chạy nền), qua kết nối WebRTC có mã hoá đầu cuối.
/// Lỗi ở bước 2: tin nhắn có dấu đỏ, bấm "Gửi lại" ([retryUpload]).
/// "Huỷ gửi" ([cancelUpload]) xoá bản nháp.
///
/// NHẬN: tin kind 15 của bạn bè thành [FileState.waiting]; máy tự nhận khối
/// khi nối thẳng được với máy người gửi, kiểm tra SHA-256 rồi giữ nguyên dạng
/// mã hoá trong cache. Ảnh được giải mã vào RAM để xem trước
/// ([imagePreview]); file chỉ được giải mã ra thư mục máy khi người dùng
/// bấm "Lưu file về máy" ([saveToDevice]).
///
/// TOR (module 5): khi "Mạng Tor" bật, nối thẳng sẽ để máy bên kia thấy địa
/// chỉ IP, nên Haha hỏi trước từng file ([approveDirect]).
class FileTransferServiceImpl implements FileTransferService {
  FileTransferServiceImpl({
    required this._store,
    required this._messaging,
    required SignalChannel signals,
    required PeerLinkFactory links,
    required this._platform,
    required this._loadKeys,
    this._useTor,
    void Function(bool active)? onTransferActive,
    DateTime Function()? clock,
    Duration retryEvery = const Duration(minutes: 5),
    Duration retryAfterInterruption = const Duration(seconds: 30),
    Duration answerTimeout = const Duration(seconds: 30),
    Duration openTimeout = const Duration(seconds: 25),
    Duration idleTimeout = const Duration(seconds: 30),
  }) : _now = clock ?? DateTime.now {
    _direct = DirectTransferEngine(
      store: _store,
      signals: signals,
      links: links,
      loadKeys: _loadKeys,
      blobDirectory: _dir,
      onProgress: _setProgress,
      onIssue: _setIssue,
      mayConnect: (m) => !(_useTor?.value ?? false) || _approved.contains(m.messageId),
      onActiveChanged: onTransferActive,
      clock: _now,
      retryEvery: retryEvery,
      retryAfterInterruption: retryAfterInterruption,
      answerTimeout: answerTimeout,
      openTimeout: openTimeout,
      idleTimeout: idleTimeout,
    );
  }

  final FileMessageStore _store;
  final MessagingService _messaging;
  final FilePlatform _platform;
  final Future<NostrKeyPair?> Function() _loadKeys;
  final DateTime Function() _now;
  final ValueListenable<bool>? _useTor;
  late final DirectTransferEngine _direct;

  final ValueNotifier<Map<String, FileProgress>> _progress =
      ValueNotifier<Map<String, FileProgress>>(const <String, FileProgress>{});
  final ValueNotifier<Map<String, DirectTransferIssue>> _issues =
      ValueNotifier<Map<String, DirectTransferIssue>>(const <String, DirectTransferIssue>{});

  /// Module 7: file người dùng đã đồng ý gửi/nhận thẳng khi Tor đang bật
  /// (chỉ trong lần chạy này của app: mở lại app thì hỏi lại).
  final Set<String> _approved = <String>{};

  /// File gốc (content://) của các bản nháp, chỉ giữ trong bộ nhớ: sau khi
  /// app khởi động lại thì chỉ còn khối đã mã hoá (nếu đã mã hoá xong).
  final Map<String, String> _sources = <String, String>{};

  /// Tín hiệu huỷ của các việc đang chạy, theo id tin nhắn.
  final Map<String, CancelSignal> _cancels = <String, CancelSignal>{};

  /// Các bản nháp chờ mã hoá, theo thứ tự bấm gửi.
  final List<String> _uploadQueue = <String>[];
  bool _uploading = false;

  /// Các tin nhắn đang được lưu về máy (không cho bấm lưu hai lần cùng lúc).
  final Set<String> _saving = <String>{};

  /// File trong cache mà một việc đang ghi (file tạm): việc dọn cache không
  /// được đụng vào.
  final Set<String> _busyPaths = <String>{};

  bool _running = false;

  /// Việc nền đang chạy (dọn dẹp, mã hoá, lưu file). [stop] chờ chúng xong,
  /// để cơ sở dữ liệu không bị đóng (xoá dữ liệu, tắt app) trong lúc một
  /// việc còn đọc/ghi.
  final Set<Future<void>> _tasks = <Future<void>>{};

  /// Tăng mỗi lần [start]/[stop]: việc cũ thấy số khác thì tự dừng.
  int _generation = 0;
  StreamSubscription<String>? _incomingSub;
  String? _blobDir;
  final Random _random = Random.secure();

  @override
  ValueListenable<Map<String, FileProgress>> get progress => _progress;

  @override
  ValueListenable<Map<String, DirectTransferIssue>> get issues => _issues;

  // ---------------------------------------------------------------------------
  // Khởi động / dừng
  // ---------------------------------------------------------------------------

  @override
  Future<void> start() async {
    if (_running) return;
    _running = true;
    final generation = ++_generation;
    _incomingSub = _messaging.incomingFiles.listen((_) => unawaited(_direct.announceAll()));
    _useTor?.addListener(_onUseTor);
    unawaited(_deleteMediaCopies());
    await _track(() async {
      try {
        await _recover(generation);
      } catch (_) {
        // Dọn dẹp là phụ: lỗi ở đây không được chặn việc gửi/nhận.
      }
    });
    if (_isCurrent(generation)) _direct.start();
  }

  /// Chạy [work] và ghi nhận nó cho tới khi xong (xem [_tasks]).
  Future<T> _track<T>(Future<T> Function() work) {
    final future = work();
    final done = future.then<void>((_) {}, onError: (Object _) {});
    _tasks.add(done);
    done.whenComplete(() => _tasks.remove(done));
    return future;
  }

  @override
  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _generation++;
    _useTor?.removeListener(_onUseTor);
    await _incomingSub?.cancel();
    _incomingSub = null;
    for (final cancel in _cancels.values) {
      cancel.cancel();
    }
    _cancels.clear();
    _uploadQueue.clear();
    _sources.clear();
    _approved.clear();
    // Ảnh đã giải mã chỉ nằm trong RAM: xoá dữ liệu thì bỏ hết.
    _previews.clear();
    _previewBytes = 0;
    _previewLoads.clear();
    await _direct.stop();
    // Mọi việc đã được báo dừng (số thế hệ đổi, tín hiệu huỷ): chờ chúng kết thúc.
    await Future.wait(_tasks.toList());
    _progress.value = const <String, FileProgress>{};
    _issues.value = const <String, DirectTransferIssue>{};
  }

  bool _isCurrent(int generation) => _running && generation == _generation;

  /// Tắt Tor: không cần hỏi nữa, nối thẳng ngay.
  void _onUseTor() {
    if (_useTor?.value ?? false) return;
    final waiting = <String>[
      for (final entry in _issues.value.entries)
        if (entry.value == DirectTransferIssue.needsApprovalTor) entry.key,
    ];
    for (final id in waiting) {
      _setIssue(id, null);
    }
    unawaited(_direct.announceAll());
  }

  @override
  Future<void> approveDirect(String messageId) async {
    _approved.add(messageId);
    if (_issues.value[messageId] == DirectTransferIssue.needsApprovalTor) {
      _setIssue(messageId, null);
    }
    if (!_running) await start();
    unawaited(_direct.announceAll());
  }

  /// Sau khi app bị tắt giữa chừng: bản nháp đang chuẩn bị thành lỗi (bấm
  /// gửi lại được), file đã nhận mà mất khối (Android dọn cache) thì chờ
  /// nhận lại, file cũ qua dịch vụ lưu file (Haha không còn tải được) thành
  /// không hỗ trợ, và xoá các file tạm, khối không còn tin nhắn nào dùng.
  Future<void> _recover(int generation) async {
    final dir = await _dir();
    for (final draft in await _store.fileMessagesIn(<FileState>{
      FileState.preparing,
    }, fromMe: true)) {
      if (!_isCurrent(generation)) return;
      if (_cancels.containsKey(draft.messageId) || _uploadQueue.contains(draft.messageId)) continue;
      await _store.updateFileState(draft.messageId, FileState.uploadFailed);
    }
    for (final got in await _store.fileMessagesIn(<FileState>{
      FileState.downloaded,
    }, fromMe: false)) {
      if (!_isCurrent(generation)) return;
      final path = _blobPathOf(dir, got.attachment);
      if (path == null || !await File(path).exists()) {
        await _store.updateFileState(
          got.messageId,
          got.attachment.isDirect ? FileState.waiting : FileState.expired,
        );
      }
    }
    for (final old in await _store.fileMessagesIn(<FileState>{
      FileState.waiting,
      FileState.downloadFailed,
    }, fromMe: false)) {
      if (!_isCurrent(generation)) return;
      if (!old.attachment.isDirect) {
        await _store.updateFileState(old.messageId, FileState.unsupported);
      }
    }
    await _cleanCache(dir, generation);
  }

  Future<void> _cleanCache(String dir, int generation) async {
    final folder = Directory(dir);
    if (!await folder.exists()) return;
    final keep = await _store.referencedBlobHashes();
    // Phần đã nhận của file đang chờ: giữ để nhận tiếp từ chỗ đó.
    final parts = <String>{
      for (final m in await _store.fileMessagesIn(<FileState>{
        FileState.waiting,
        FileState.downloadFailed,
      }, fromMe: false))
        if (m.attachment.transferId != null) '${m.attachment.transferId}.part',
    };
    await for (final entity in folder.list()) {
      if (!_isCurrent(generation)) return;
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      final hash = name.endsWith('.blob') ? name.substring(0, name.length - 5) : null;
      // Đang dùng: khối của một tin nhắn, phần đang nhận, hoặc file của việc đang chạy.
      if (hash != null && keep.contains(hash)) continue;
      if (parts.contains(name)) continue;
      if (_busyPaths.any((busy) => entity.path.startsWith(busy))) continue;
      try {
        await entity.delete();
      } on FileSystemException {
        // Thử lại lần sau.
      }
    }
  }

  Future<String> _dir() async {
    final dir = _blobDir ??= await _platform.blobDirectory();
    await Directory(dir).create(recursive: true);
    return dir;
  }

  /// Đường dẫn khối của một file (đặt tên theo SHA-256 của khối, nên không lộ
  /// gì và hai tin nhắn cùng một khối dùng chung một file).
  static String? _blobPathOf(String dir, FileAttachment attachment) {
    final hash = attachment.blobSha256;
    if (hash == null || !Hex.isLowercase(hash, 64)) return null;
    return '$dir${Platform.pathSeparator}$hash.blob';
  }

  // ---------------------------------------------------------------------------
  // Gửi
  // ---------------------------------------------------------------------------

  @override
  Future<PickedFile?> pickFile() async {
    final PickedFile? picked;
    try {
      picked = await _platform.pickFile();
    } on FilePlatformException {
      throw FileTransferException(l10n.couldNotOpenTheFilePicker);
    }
    // Đổi tên ngay lúc chọn: bảng xác nhận cũng hiện tên mới.
    return picked?.renamedAt(_now());
  }

  /// Module 6: thông báo khi người nhận chưa là bạn bè.
  static String get friendsOnlyMessage => l10n.onlyFriendsCanSendEachOther3;

  @override
  Future<String> sendFile(String peerPubkey, PickedFile file) async {
    if (file.tooLarge) throw FileTransferException(tooLargeMessage);
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw FileTransferException(l10n.invalidReceiver);
    if (!await _store.isFriend(peer)) throw FileTransferException(friendsOnlyMessage);
    if (!_running) await start();
    final draftId = 'local-${_randomHex(16)}';
    await _store.saveOutgoingFileDraft(
      draftId: draftId,
      peerPubkey: peer,
      attachment: FileAttachment(
        fileName: FileMessageCodec.cleanFileName(file.name) ?? FileMessageCodec.unnamedFile,
        // Android có thể không biết kích thước (-1): sẽ biết sau khi mã hoá.
        size: max(0, file.size),
        mimeType: FileMessageCodec.cleanMimeType(file.mimeType),
        keyScheme: FileKeySchemes.p2pV1,
      ),
      createdAt: _now(),
    );
    _sources[draftId] = file.source;
    _enqueueUpload(draftId);
    return draftId;
  }

  /// Thông báo khi file quá lớn (hiện thẳng cho người dùng).
  static String get tooLargeMessage => FileLimits.tooLargeMessage;

  @override
  Future<void> retryUpload(String draftId) async {
    final draft = await _store.getFileMessage(draftId);
    if (draft == null || !draft.fromMe || draft.fileState != FileState.uploadFailed) return;
    final blob = _blobPathOf(await _dir(), draft.attachment);
    final hasBlob = blob != null && await File(blob).exists() && draft.attachment.fileKey != null;
    if (!hasBlob && !_sources.containsKey(draftId)) {
      throw FileTransferException(l10n.theOriginalFileIsGoneCancel);
    }
    if (!_running) await start();
    await _store.updateFileState(draftId, FileState.preparing);
    _enqueueUpload(draftId);
  }

  @override
  Future<void> cancelUpload(String draftId) async {
    _cancels[draftId]?.cancel();
    _uploadQueue.remove(draftId);
    _sources.remove(draftId);
    final draft = await _store.getFileMessage(draftId);
    if (!await _store.deleteFileDraft(draftId)) return;
    _setProgress(draftId, null);
    final dir = await _dir();
    await _deleteQuietly('$dir${Platform.pathSeparator}$draftId.tmp');
    // Khối đã mã hoá: xoá nếu không tin nhắn nào khác dùng.
    final blob = draft == null ? null : _blobPathOf(dir, draft.attachment);
    if (blob != null &&
        !(await _store.referencedBlobHashes()).contains(draft!.attachment.blobSha256)) {
      await _deleteQuietly(blob);
    }
  }

  void _enqueueUpload(String draftId) {
    if (!_uploadQueue.contains(draftId)) _uploadQueue.add(draftId);
    _setProgress(draftId, const FileProgress(FileStep.encrypting, 0));
    unawaited(_track(_pumpUploads));
  }

  Future<void> _pumpUploads() async {
    if (_uploading) return;
    _uploading = true;
    try {
      while (_running && _uploadQueue.isNotEmpty) {
        final draftId = _uploadQueue.removeAt(0);
        await _upload(draftId, _generation);
      }
    } finally {
      _uploading = false;
    }
  }

  Future<void> _upload(String draftId, int generation) async {
    final cancel = _cancels[draftId] = CancelSignal();
    try {
      final draft = await _store.getFileMessage(draftId);
      if (draft == null || draft.fileState != FileState.preparing) return;
      final keys = await _loadKeys();
      if (keys == null) throw FileTransferException(l10n.noIdentityYet);
      final dir = await _dir();
      var attachment = draft.attachment;

      // Bước 1: mã hoá bằng khoá ngẫu nhiên mới (bỏ qua nếu khối của lần
      // trước vẫn còn).
      var blobPath = _blobPathOf(dir, attachment);
      if (blobPath == null || !await File(blobPath).exists() || attachment.fileKey == null) {
        final source = _sources[draftId];
        if (source == null) {
          throw FileTransferException(l10n.theOriginalFileIsGoneCancel);
        }
        final fileKey = HahaFileFormat.randomFileKey(_random);
        final salt = HahaFileFormat.randomSalt(_random);
        final key = HahaFileFormat.deriveDirectFileKey(fileKey, salt);
        final tmp = '$dir${Platform.pathSeparator}$draftId.tmp';
        _setProgress(draftId, const FileProgress(FileStep.encrypting, 0));
        final EncryptedFile encrypted;
        _busyPaths.add(tmp);
        try {
          encrypted = await _platform.encryptToBlob(
            source: source,
            blobPath: tmp,
            key: key,
            salt: salt,
            noncePrefix: HahaFileFormat.randomNoncePrefix(_random),
            maxPlainSize: FileLimits.maxFileBytes,
            onProgress: (f) => _setProgress(draftId, FileProgress(FileStep.encrypting, f)),
            cancel: cancel,
          );
        } catch (_) {
          await _deleteQuietly(tmp);
          rethrow;
        } finally {
          _busyPaths.remove(tmp);
        }
        attachment = FileAttachment(
          fileName: attachment.fileName,
          size: encrypted.plainSize,
          mimeType: attachment.mimeType,
          blobSha256: encrypted.sha256Hex,
          blobSize: encrypted.blobSize,
          keyScheme: FileKeySchemes.p2pV1,
          transferId: _randomHex(16),
          fileKey: Hex.encode(fileKey),
          // Giờ bấm gửi + 72 giờ: cùng mốc với giờ của tin nhắn kind 15.
          expiresAt: draft.createdAt.add(directTransferLifetime),
        );
        blobPath = _blobPathOf(dir, attachment)!;
        await File(tmp).rename(blobPath);
        if (!_isCurrent(generation) ||
            !await _store.updateFileState(draftId, FileState.preparing, attachment: attachment)) {
          // Bản nháp đã bị huỷ trong lúc mã hoá.
          await _deleteQuietly(blobPath);
          return;
        }
      }
      if (cancel.isCancelled || !_isCurrent(generation)) return;

      // Bước 2: báo người nhận bằng tin nhắn NIP-17 (kind 15), không có khoá.
      final id = await _messaging.sendFile(draftId, draft.peerPubkey, attachment, draft.createdAt);
      if (id == null) {
        // Bị huỷ đúng lúc vừa mã hoá xong: không gửi gì, xoá khối.
        if (!(await _store.referencedBlobHashes()).contains(attachment.blobSha256)) {
          await _deleteQuietly(blobPath);
        }
      }
      _sources.remove(draftId);
      // Bước 3: nối thẳng ngay nếu máy người nhận đang mở Haha.
      if (id != null) unawaited(_direct.announceAll());
    } catch (error) {
      if (cancel.isCancelled || !_isCurrent(generation)) return;
      // Mã hoá lỗi: dấu đỏ + "Gửi lại". File quá lớn thì không giữ file gốc
      // nữa (gửi lại cũng vô ích).
      if (error is FilePlatformException && error.error == FilePlatformError.tooLarge) {
        _sources.remove(draftId);
      }
      await _store.updateFileState(draftId, FileState.uploadFailed);
    } finally {
      if (identical(_cancels[draftId], cancel)) _cancels.remove(draftId);
      _setProgress(draftId, null);
    }
  }

  // ---------------------------------------------------------------------------
  // Nhận: máy tự nhận khi nối thẳng được ([DirectTransferEngine])
  // ---------------------------------------------------------------------------

  @override
  Future<void> retryDownload(String messageId) async {
    final message = await _store.getFileMessage(messageId);
    if (message == null || message.fromMe) return;
    if (!message.attachment.isDirect) {
      throw FileTransferException(l10n.thisFileWasSentThroughThe);
    }
    if (message.fileState != FileState.downloadFailed && message.fileState != FileState.corrupted) {
      return;
    }
    await _store.updateFileState(messageId, FileState.waiting);
    if (!_running) await start();
    unawaited(_direct.announceAll());
  }

  /// Khối của file đã nhận bị Android dọn khỏi cache: chờ nhận lại.
  Future<void> _receiveAgain(FileMessageRecord message) async {
    if (message.fromMe || !message.attachment.isDirect) return;
    await _store.updateFileState(message.messageId, FileState.waiting);
    if (_running) unawaited(_direct.announceAll());
  }

  // ---------------------------------------------------------------------------
  // Lưu về máy: giải mã lúc này, không sớm hơn
  // ---------------------------------------------------------------------------

  @override
  Future<String> saveToDevice(String messageId) => _track(() => _saveToDevice(messageId));

  Future<String> _saveToDevice(String messageId) async {
    if (!_saving.add(messageId)) {
      throw FileTransferException(l10n.thisFileIsBeingSaved);
    }
    try {
      final message = await _store.getFileMessage(messageId);
      if (message == null) throw FileTransferException(l10n.messageNotFound);
      final attachment = message.attachment;
      final dir = await _dir();
      final blobPath = _blobPathOf(dir, attachment);
      final ready = message.fromMe
          ? _senderStates.contains(message.fileState)
          : message.fileState == FileState.downloaded;
      if (!ready || blobPath == null) {
        throw FileTransferException(l10n.theFileHasNotFinishedDownloading);
      }
      if (!await File(blobPath).exists()) {
        if (!message.fromMe && message.attachment.isDirect) {
          // Android đã dọn cache: nhận lại rồi người dùng bấm lưu lần nữa.
          await _receiveAgain(message);
          throw FileTransferException(l10n.theFileWasRemovedFromThe);
        }
        throw FileTransferException(l10n.thisPhoneNoLongerHasA);
      }
      final keys = await _loadKeys();
      if (keys == null) throw FileTransferException(l10n.noIdentityYet);
      final Uint8List key;
      try {
        key = await _fileKey(blobPath, attachment, keys, message.peerPubkey);
      } on FormatException {
        if (!message.fromMe) await _store.updateFileState(messageId, FileState.corrupted);
        throw FileTransferException(badBlobMessage);
      }

      _setProgress(messageId, const FileProgress(FileStep.saving, 0));
      try {
        return await _platform.saveToDownloads(
          blobPath: blobPath,
          key: key,
          fileName: attachment.fileName,
          mimeType: attachment.mimeType,
          onProgress: (f) => _setProgress(messageId, FileProgress(FileStep.saving, f)),
        );
      } on FilePlatformException catch (e) {
        if (e.error == FilePlatformError.badBlob) {
          if (!message.fromMe) await _store.updateFileState(messageId, FileState.corrupted);
          throw FileTransferException(badBlobMessage);
        }
        if (e.error == FilePlatformError.storage) {
          throw FileTransferException(l10n.couldNotWriteToThePhone);
        }
        throw FileTransferException(l10n.couldNotSaveTheFileTry);
      }
    } finally {
      _saving.remove(messageId);
      _setProgress(messageId, null);
    }
  }

  static String get badBlobMessage => l10n.couldNotDecryptTheFileIt;

  /// Trạng thái của bên gửi mà máy còn giữ khối để lưu về máy hoặc xem trước.
  static const Set<FileState> _senderStates = <FileState>{
    FileState.uploaded,
    FileState.transferred,
    FileState.expired,
  };

  /// Khoá giải mã khối [blobPath]; muối nằm trong đầu khối.
  /// * File gửi thẳng (module 7): khoá = HKDF(khoá file ngẫu nhiên, muối).
  ///   Khoá file chỉ đi qua kết nối thẳng đã mã hoá đầu cuối, không bao giờ
  ///   qua relay ([HahaFileFormat.deriveDirectFileKey]).
  /// * File cũ (qua dịch vụ lưu file): khoá = HKDF(ECDH(khoá riêng tư của
  ///   mình, khoá công khai người kia), muối).
  /// Ném [FormatException] khi đầu khối hỏng hoặc thiếu khoá file.
  Future<Uint8List> _fileKey(
    String blobPath,
    FileAttachment attachment,
    NostrKeyPair keys,
    String peerPubkey,
  ) async {
    final HahaFileHeader header;
    final raf = await File(blobPath).open();
    try {
      header = HahaFileFormat.parseHeader(await raf.read(HahaFileFormat.headerLength));
    } finally {
      await raf.close();
    }
    if (attachment.isDirect) {
      final fileKey = attachment.fileKey;
      if (fileKey == null || !Hex.isLowercase(fileKey, 64)) {
        throw const FormatException('Missing file key');
      }
      return HahaFileFormat.deriveDirectFileKey(Hex.decode(fileKey), header.salt);
    }
    return HahaFileFormat.deriveFileKeyFor(keys.privateKeyHex, peerPubkey, header.salt);
  }

  // ---------------------------------------------------------------------------
  // Xem trước ảnh: giải mã vào RAM, không ghi ra thư mục nào
  // ---------------------------------------------------------------------------

  /// Tổng dung lượng ảnh đã giải mã được giữ lại trong RAM để cuộn lên
  /// xuống không phải giải mã lại.
  static const int previewCacheBytes = 64 * 1000 * 1000;

  /// Ảnh đã giải mã, theo mã băm khối; cũ trước, mới dùng sau cùng.
  final Map<String, Uint8List> _previews = <String, Uint8List>{};
  int _previewBytes = 0;

  /// Các lần giải mã đang chạy, để hai bong bóng cùng một ảnh chỉ giải mã một lần.
  final Map<String, Future<Uint8List?>> _previewLoads = <String, Future<Uint8List?>>{};

  @override
  Future<Uint8List?> imagePreview(String messageId) async {
    final message = await _store.getFileMessage(messageId);
    if (message == null || !message.attachment.isPreviewableImage) return null;
    final hash = message.attachment.blobSha256;
    if (hash == null) return null;
    final cached = _previews.remove(hash);
    if (cached != null) {
      _previews[hash] = cached;
      return cached;
    }
    final running = _previewLoads[hash];
    if (running != null) return running;
    final load = _loadPreview(message, hash);
    _previewLoads[hash] = load;
    try {
      return await load;
    } finally {
      if (identical(_previewLoads[hash], load)) _previewLoads.remove(hash);
    }
  }

  Future<Uint8List?> _loadPreview(FileMessageRecord message, String hash) async {
    final generation = _generation;
    // Bên nhận: chỉ khi đã tải xong. Bên gửi: khối đã mã hoá còn trong cache.
    if (!message.fromMe && message.fileState != FileState.downloaded) return null;
    final blobPath = _blobPathOf(await _dir(), message.attachment);
    if (blobPath == null) return null;
    if (!await File(blobPath).exists()) {
      // Android đã dọn cache: nhận lại, ảnh hiện khi nhận xong.
      if (_running) await _receiveAgain(message);
      return null;
    }
    final keys = await _loadKeys();
    if (keys == null) return null;
    try {
      final key = await _fileKey(blobPath, message.attachment, keys, message.peerPubkey);
      final bytes = await _platform.decryptToMemory(
        blobPath: blobPath,
        key: key,
        maxPlainSize: FileLimits.maxPreviewBytes,
      );
      if (generation != _generation) return null;
      _rememberPreview(hash, bytes);
      return bytes;
    } on FormatException {
      return _badPreview(message);
    } on FilePlatformException catch (e) {
      if (e.error == FilePlatformError.badBlob) return _badPreview(message);
      // Quá lớn, hết bộ nhớ...: chỉ không xem trước, vẫn lưu về máy được.
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // 26/11/2026: video and audio playback from a temporary decrypted copy
  // ---------------------------------------------------------------------------

  /// Folder of the decrypted copies being played, inside the blob folder,
  /// so the panic wipe (which deletes the whole blob folder) removes them.
  Future<String> _mediaDir() async =>
      '${await _dir()}${Platform.pathSeparator}$mediaFolder';

  /// Name of the folder of decrypted copies.
  static const String mediaFolder = 'play';

  @override
  Future<String?> openMedia(
    String messageId, {
    void Function(double fraction)? onProgress,
  }) async {
    final message = await _store.getFileMessage(messageId);
    if (message == null || !message.attachment.isPlayable) return null;
    // Receiver: only once received. Sender: the encrypted copy in the cache.
    if (!message.fromMe && message.fileState != FileState.downloaded) return null;
    final blobPath = _blobPathOf(await _dir(), message.attachment);
    if (blobPath == null) return null;
    if (!await File(blobPath).exists()) {
      if (_running && !message.fromMe) await _receiveAgain(message);
      return null;
    }
    final keys = await _loadKeys();
    if (keys == null) return null;
    final ext = fileExtensionOf(message.attachment.fileName);
    final dir = await _mediaDir();
    final random = Random.secure();
    final name = List<String>.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final outPath = '$dir${Platform.pathSeparator}$name${ext == null ? '' : '.$ext'}';
    try {
      final key = await _fileKey(blobPath, message.attachment, keys, message.peerPubkey);
      await _platform.decryptToFile(
        blobPath: blobPath,
        key: key,
        outPath: outPath,
        onProgress: onProgress,
      );
      return outPath;
    } on FormatException {
      await _badPreview(message);
      return null;
    } on FilePlatformException catch (e) {
      if (e.error == FilePlatformError.badBlob) {
        await _badPreview(message);
        return null;
      }
      throw FileTransferException(l10n.couldNotWriteToThePhone);
    }
  }

  @override
  Future<void> closeMedia(String path) async {
    try {
      final dir = await _mediaDir();
      // Only our own temporary copies.
      if (!File(path).absolute.path.startsWith(Directory(dir).absolute.path)) return;
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Deleted at the next start.
    }
  }

  /// Deletes copies left by a player that did not close (app killed).
  Future<void> _deleteMediaCopies() async {
    try {
      final dir = Directory(await _mediaDir());
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }

  Future<Uint8List?> _badPreview(FileMessageRecord message) async {
    if (!message.fromMe) await _store.updateFileState(message.messageId, FileState.corrupted);
    throw FileTransferException(badBlobMessage);
  }

  void _rememberPreview(String hash, Uint8List bytes) {
    if (bytes.length > previewCacheBytes) return;
    _previews[hash] = bytes;
    _previewBytes += bytes.length;
    while (_previewBytes > previewCacheBytes) {
      final oldest = _previews.keys.first;
      _previewBytes -= _previews.remove(oldest)!.length;
    }
  }

  // ---------------------------------------------------------------------------
  // Tiện ích
  // ---------------------------------------------------------------------------

  /// Cập nhật tiến độ; chỉ báo giao diện khi phần trăm hoặc bước đổi.
  void _setProgress(String messageId, FileProgress? value) {
    final current = _progress.value;
    if (current[messageId] == value) return;
    final next = Map<String, FileProgress>.of(current);
    if (value == null) {
      next.remove(messageId);
    } else {
      next[messageId] = value;
    }
    _progress.value = Map<String, FileProgress>.unmodifiable(next);
  }

  /// Cập nhật vấn đề nối thẳng của một file; chỉ báo giao diện khi đổi.
  void _setIssue(String messageId, DirectTransferIssue? value) {
    final current = _issues.value;
    if (current[messageId] == value) return;
    final next = Map<String, DirectTransferIssue>.of(current);
    if (value == null) {
      next.remove(messageId);
    } else {
      next[messageId] = value;
    }
    _issues.value = Map<String, DirectTransferIssue>.unmodifiable(next);
  }

  String _randomHex(int bytes) => List<String>.generate(
    bytes,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  static Future<void> _deleteQuietly(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Được dọn ở lần khởi động sau.
    }
  }

  /// Xoá cả thư mục khối (khi xoá toàn bộ dữ liệu). Gọi sau [stop].
  static Future<void> deleteBlobDirectory(FilePlatform platform) async {
    final dir = Directory(await platform.blobDirectory());
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
