import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../domain/chat_models.dart';
import '../domain/file_models.dart';
import '../files/file_message_store.dart';
import '../files/haha_file_format.dart';
import '../nostr/crypto/hex.dart';
import '../nostr/keys.dart';
import 'p2p_frames.dart';
import 'p2p_session_crypto.dart';
import 'p2p_signal.dart';
import 'peer_link.dart';
import 'signal_channel.dart';

/// Module 7: gửi file THẲNG giữa hai app Haha đang chạy (kể cả chạy nền),
/// không qua máy chủ trung gian nào.
///
/// Ai làm gì:
/// * Máy gửi giữ khối mã hoá trong cache ([FileState.uploaded]) tới
///   [directTransferLifetime] (72 giờ) và báo "have" cho máy nhận mỗi khi
///   mở app, khi relay kết nối lại (đổi mạng) và mỗi [retryEvery].
/// * Máy nhận ([FileState.waiting]) báo "ready" vào đúng các lúc đó, và khi
///   nghe "have". Ai mở app sau thì người đó gọi, nên chỉ cần hai app cùng
///   chạy một lúc.
/// * Máy gửi nghe "ready" thì dựng kết nối WebRTC (offer), máy nhận trả lời
///   (answer). Tín hiệu đi qua relay trong gift wrap tạm, relay không lưu.
/// * Hai máy xác thực khoá phiên đầu cuối ([P2pSessionKeys]), máy gửi đưa
///   khoá file (đã bọc) rồi khối mã hoá, từ chỗ máy nhận đã có (gửi tiếp
///   sau khi bị ngắt). Máy nhận kiểm tra SHA-256 của cả khối với mã băm
///   trong tin nhắn đã ký rồi mới nhận ([FileState.downloaded]); máy gửi
///   thành [FileState.transferred].
/// * Không nối thẳng được (mạng chặn): báo [DirectTransferIssue.noDirectRoute]
///   và thử lại khi đổi mạng và mỗi [retryEvery], trong 72 giờ. Không có
///   đường vòng qua máy chủ nào (lựa chọn của chị ngày 05/11/2026).
/// * Chỉ bạn bè (module 6): tín hiệu của người không phải bạn bè bị bỏ qua,
///   không trả lời gì (không để người lạ biết mình đang mở app).
/// * "Mạng Tor" đang bật ([mayConnect] false): không nối thẳng khi người dùng
///   chưa đồng ý cho file đó ([DirectTransferIssue.needsApprovalTor]), vì
///   máy bên kia sẽ thấy địa chỉ IP.
class DirectTransferEngine {
  DirectTransferEngine({
    required this._store,
    required this._signals,
    required this._links,
    required this._loadKeys,
    required this._blobDirectory,
    required this._onProgress,
    required this._onIssue,
    bool Function(FileMessageRecord message)? mayConnect,
    this._onActiveChanged,
    DateTime Function()? clock,
    this.retryEvery = const Duration(minutes: 5),
    this.retryAfterInterruption = const Duration(seconds: 30),
    this.answerTimeout = const Duration(seconds: 30),
    this.openTimeout = const Duration(seconds: 25),
    this.idleTimeout = const Duration(seconds: 30),
    this.resultTimeout = const Duration(minutes: 3),
    this.maxSessions = 2,
    Random? random,
  }) : _mayConnect = mayConnect ?? ((_) => true),
       _now = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  final FileMessageStore _store;
  final SignalChannel _signals;
  final PeerLinkFactory _links;
  final Future<NostrKeyPair?> Function() _loadKeys;
  final Future<String> Function() _blobDirectory;
  final void Function(String messageId, FileProgress? progress) _onProgress;
  final void Function(String messageId, DirectTransferIssue? issue) _onIssue;
  final bool Function(FileMessageRecord message) _mayConnect;
  final void Function(bool active)? _onActiveChanged;
  final DateTime Function() _now;
  final Random _random;

  /// Thử lại (báo "have"/"ready") sau chừng này.
  final Duration retryEvery;

  /// Bị ngắt giữa chừng: thử lại sớm hơn.
  final Duration retryAfterInterruption;
  final Duration answerTimeout;
  final Duration openTimeout;
  final Duration idleTimeout;

  /// Máy nhận tính SHA-256 của khối tới 500 MB: chờ kết quả lâu hơn.
  final Duration resultTimeout;

  /// Số lần truyền chạy cùng lúc.
  final int maxSessions;

  /// Lần truyền đang chạy, theo mã lần truyền.
  final Map<String, _Session> _sessions = <String, _Session>{};

  bool _running = false;
  int _generation = 0;
  StreamSubscription<IncomingSignal>? _signalSub;
  Timer? _timer;
  Timer? _soon;
  ConnectionStatus _lastStatus = ConnectionStatus.offline;

  bool get isRunning => _running;

  /// Có lần truyền nào đang chạy không (để giữ máy thức).
  bool get active => _sessions.isNotEmpty;

  void start() {
    if (_running) return;
    _running = true;
    _generation++;
    _signalSub = _signals.signals.listen((signal) => unawaited(_handleSignal(signal)));
    _lastStatus = _signals.connectionStatus.value;
    _signals.connectionStatus.addListener(_onConnection);
    _timer = Timer.periodic(retryEvery, (_) => unawaited(announceAll()));
    unawaited(announceAll());
  }

  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _generation++;
    _signals.connectionStatus.removeListener(_onConnection);
    await _signalSub?.cancel();
    _signalSub = null;
    _timer?.cancel();
    _timer = null;
    _soon?.cancel();
    _soon = null;
    final sessions = _sessions.values.toList();
    for (final session in sessions) {
      session.cancel();
    }
    await Future.wait(<Future<void>>[for (final s in sessions) s.done]);
    _sessions.clear();
    _activeChanged();
  }

  void _onConnection() {
    final status = _signals.connectionStatus.value;
    final was = _lastStatus;
    _lastStatus = status;
    // Vừa kết nối lại relay (mở app, đổi Wi-Fi/4G): thử nối thẳng lại.
    if (status == ConnectionStatus.connected && was != ConnectionStatus.connected) {
      unawaited(announceAll());
    }
  }

  void _announceSoon(Duration delay) {
    if (!_running) return;
    _soon?.cancel();
    _soon = Timer(delay, () => unawaited(announceAll()));
  }

  /// Báo cho bên kia mọi file đang chờ: "have" (mình gửi) và "ready" (mình
  /// nhận). Gọi khi có file mới, khi người dùng đồng ý gửi thẳng lúc bật
  /// Tor, và tự gọi theo lịch.
  Future<void> announceAll() async {
    if (!_running) return;
    final generation = _generation;
    try {
      await _refreshStates(generation);
      if (_signals.connectionStatus.value != ConnectionStatus.connected) return;
      final outgoing = await _store.fileMessagesIn(<FileState>{FileState.uploaded}, fromMe: true);
      for (final m in outgoing) {
        if (!_isCurrent(generation)) return;
        final id = m.attachment.transferId;
        if (!m.attachment.isDirect || id == null || _sessions.containsKey(id)) continue;
        if (!await _store.isFriend(m.peerPubkey)) continue;
        if (!_allowed(m)) continue;
        await _send(m.peerPubkey, P2pSignal(type: P2pSignalType.have, transferId: id));
      }
      final incoming = await _store.fileMessagesIn(<FileState>{
        FileState.waiting,
        FileState.downloadFailed,
      }, fromMe: false);
      for (final m in incoming) {
        if (!_isCurrent(generation)) return;
        await _sendReady(m);
      }
    } catch (_) {
      // Thử lại ở lần sau.
    }
  }

  /// Hết hạn 72 giờ; file của người vừa thành bạn bè thì chờ nhận.
  Future<void> _refreshStates(int generation) async {
    final now = _now();
    final all = await _store.fileMessagesIn(<FileState>{
      FileState.uploaded,
      FileState.waiting,
      FileState.downloadFailed,
      FileState.notFriends,
    });
    for (final m in all) {
      if (!_isCurrent(generation)) return;
      if (!m.attachment.isDirect) continue;
      final id = m.attachment.transferId;
      if (id != null && _sessions.containsKey(id)) continue;
      if (m.attachment.isExpiredAt(now)) {
        await _store.updateFileState(m.messageId, FileState.expired);
        _onIssue(m.messageId, null);
        continue;
      }
      if (m.fileState == FileState.notFriends && await _store.isFriend(m.peerPubkey)) {
        await _store.updateFileState(m.messageId, FileState.waiting);
      }
    }
  }

  Future<void> _sendReady(FileMessageRecord m) async {
    final id = m.attachment.transferId;
    if (!m.attachment.isDirect || id == null || _sessions.containsKey(id)) return;
    if (m.attachment.isExpiredAt(_now())) return;
    if (!await _store.isFriend(m.peerPubkey)) return;
    if (!_allowed(m)) return;
    await _send(m.peerPubkey, P2pSignal(type: P2pSignalType.ready, transferId: id));
  }

  /// Tor đang bật mà người dùng chưa đồng ý cho file này: báo và chờ.
  bool _allowed(FileMessageRecord m) {
    if (_mayConnect(m)) return true;
    _onIssue(m.messageId, DirectTransferIssue.needsApprovalTor);
    return false;
  }

  Future<bool> _send(String peer, P2pSignal signal) async {
    try {
      return await _signals.sendSignal(peer, signal.encode());
    } catch (_) {
      return false;
    }
  }

  bool _isCurrent(int generation) => _running && generation == _generation;

  // ---------------------------------------------------------------------------
  // Tín hiệu
  // ---------------------------------------------------------------------------

  Future<void> _handleSignal(IncomingSignal incoming) async {
    if (!_running) return;
    try {
      final signal = P2pSignal.decode(incoming.content);
      if (signal == null) return;
      final peer = incoming.senderPubkey;
      // Người không phải bạn bè: im lặng, kể cả không báo lỗi.
      if (!await _store.isFriend(peer)) return;
      switch (signal.type) {
        case P2pSignalType.have:
          await _onHave(peer, signal);
        case P2pSignalType.ready:
          await _onReady(peer, signal);
        case P2pSignalType.offer:
          await _onOffer(peer, signal);
        case P2pSignalType.answer:
          _onAnswer(peer, signal);
        case P2pSignalType.bye:
          await _onBye(peer, signal);
      }
    } catch (_) {
      // Một tín hiệu hỏng không được làm dừng việc khác.
    }
  }

  Future<FileMessageRecord?> _find(String peer, String transferId, {required bool fromMe}) async {
    final states = fromMe
        ? <FileState>{FileState.uploaded, FileState.transferred, FileState.expired}
        : <FileState>{
            FileState.waiting,
            FileState.downloadFailed,
            FileState.corrupted,
            FileState.downloaded,
            FileState.expired,
          };
    for (final m in await _store.fileMessagesIn(states, fromMe: fromMe)) {
      if (m.peerPubkey == peer && m.attachment.transferId == transferId) return m;
    }
    return null;
  }

  /// Máy nhận: máy gửi vừa mở app.
  Future<void> _onHave(String peer, P2pSignal signal) async {
    final m = await _find(peer, signal.transferId, fromMe: false);
    if (m == null) return;
    if (m.fileState == FileState.downloaded) {
      await _send(
        peer,
        P2pSignal(type: P2pSignalType.bye, transferId: signal.transferId, reason: P2pByeReason.done),
      );
      return;
    }
    if (m.fileState == FileState.waiting || m.fileState == FileState.downloadFailed) {
      await _sendReady(m);
    }
  }

  /// Máy gửi: máy nhận sẵn sàng, dựng kết nối.
  Future<void> _onReady(String peer, P2pSignal signal) async {
    final m = await _find(peer, signal.transferId, fromMe: true);
    if (m == null || !m.attachment.isDirect) return;
    if (m.fileState == FileState.expired || m.attachment.isExpiredAt(_now())) {
      await _send(
        peer,
        P2pSignal(type: P2pSignalType.bye, transferId: signal.transferId, reason: P2pByeReason.gone),
      );
      return;
    }
    if (_sessions.containsKey(signal.transferId) || _sessions.length >= maxSessions) return;
    if (!_allowed(m)) return;
    _begin(signal.transferId, m, (session) => _runOffer(session, peer, m));
  }

  /// Máy nhận: máy gửi đưa offer.
  Future<void> _onOffer(String peer, P2pSignal signal) async {
    final m = await _find(peer, signal.transferId, fromMe: false);
    if (m == null) return;
    if (m.fileState == FileState.downloaded) {
      await _send(
        peer,
        P2pSignal(type: P2pSignalType.bye, transferId: signal.transferId, reason: P2pByeReason.done),
      );
      return;
    }
    if (m.fileState != FileState.waiting && m.fileState != FileState.downloadFailed) return;
    if (m.attachment.isExpiredAt(_now())) return;
    if (!_allowed(m)) return;
    final existing = _sessions[signal.transferId];
    if (existing != null) {
      if (existing.sessionId == signal.sessionId) return;
      // Máy gửi đã bắt đầu lại (mở lại app): bỏ phiên cũ.
      existing.cancel();
      await existing.done;
    }
    if (_sessions.length >= maxSessions) return;
    _begin(signal.transferId, m, (session) => _runAnswer(session, peer, m, signal));
  }

  void _onAnswer(String peer, P2pSignal signal) {
    final session = _sessions[signal.transferId];
    if (session == null || session.peer != peer || session.sessionId != signal.sessionId) return;
    final answer = session.answer;
    if (answer != null && !answer.isCompleted) answer.complete(signal);
  }

  Future<void> _onBye(String peer, P2pSignal signal) async {
    if (signal.reason == P2pByeReason.done) {
      final m = await _find(peer, signal.transferId, fromMe: true);
      if (m != null && m.fileState == FileState.uploaded) {
        await _store.updateFileState(m.messageId, FileState.transferred);
        _onIssue(m.messageId, null);
      }
    } else if (signal.reason == P2pByeReason.gone) {
      final m = await _find(peer, signal.transferId, fromMe: false);
      if (m != null &&
          (m.fileState == FileState.waiting || m.fileState == FileState.downloadFailed)) {
        _sessions[signal.transferId]?.cancel();
        await _store.updateFileState(m.messageId, FileState.expired);
        _onIssue(m.messageId, null);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Phiên
  // ---------------------------------------------------------------------------

  void _begin(String transferId, FileMessageRecord m, Future<void> Function(_Session) run) {
    final session = _Session(transferId, m.peerPubkey, m.messageId);
    _sessions[transferId] = session;
    _activeChanged();
    final generation = _generation;
    _onIssue(m.messageId, null);
    _onProgress(m.messageId, const FileProgress(FileStep.connecting, 0));
    session.done = () async {
      var finished = false;
      try {
        await run(session);
        finished = true;
      } on _Interrupted {
        if (_isCurrent(generation)) {
          _onIssue(m.messageId, DirectTransferIssue.interrupted);
          _announceSoon(retryAfterInterruption);
        }
      } on PeerLinkException catch (e) {
        if (_isCurrent(generation) && !session.isCancelled) {
          if (e.failure == PeerLinkFailure.noRoute) {
            _onIssue(m.messageId, DirectTransferIssue.noDirectRoute);
          } else if (session.dataStarted) {
            _onIssue(m.messageId, DirectTransferIssue.interrupted);
            _announceSoon(retryAfterInterruption);
          }
        }
      } catch (_) {
        if (_isCurrent(generation) && !session.isCancelled && session.dataStarted) {
          _onIssue(m.messageId, DirectTransferIssue.interrupted);
          _announceSoon(retryAfterInterruption);
        }
      } finally {
        await session.closeLink();
        if (identical(_sessions[transferId], session)) _sessions.remove(transferId);
        _onProgress(m.messageId, null);
        _activeChanged();
        // Một chỗ trống: file đang chờ (hết lượt vì [maxSessions], hoặc vừa
        // phải nhận lại trong lúc phiên này đóng) được báo lại ngay.
        if (finished && _isCurrent(generation)) _announceSoon(const Duration(seconds: 1));
      }
    }();
  }

  void _activeChanged() => _onActiveChanged?.call(_sessions.isNotEmpty);

  String _randomHex(int bytes) =>
      Hex.encode(List<int>.generate(bytes, (_) => _random.nextInt(256)));

  /// Máy gửi: offer -> answer -> mở kênh -> gửi.
  Future<void> _runOffer(_Session session, String peer, FileMessageRecord m) async {
    final keys = await _loadKeys();
    if (keys == null) return;
    final dir = await _blobDirectory();
    final hash = m.attachment.blobSha256;
    final fileKey = m.attachment.fileKey;
    final blob = hash == null ? null : File('$dir${Platform.pathSeparator}$hash.blob');
    if (blob == null || fileKey == null || !await blob.exists()) {
      // Android đã dọn cache: không còn gì để gửi.
      await _store.updateFileState(m.messageId, FileState.expired);
      await _send(
        peer,
        P2pSignal(type: P2pSignalType.bye, transferId: session.transferId, reason: P2pByeReason.gone),
      );
      return;
    }
    final sessionId = _randomHex(16);
    final ephemeral = NostrKeyPair.generate(random: _random);
    session.sessionId = sessionId;
    session.answer = Completer<P2pSignal?>();
    final link = await session.open(() => _links.create(offerer: true));
    final offerSdp = await link.createOffer();
    if (session.isCancelled) return;
    final sent = await _send(
      peer,
      P2pSignal(
        type: P2pSignalType.offer,
        transferId: session.transferId,
        sessionId: sessionId,
        sdp: offerSdp,
        ephemeralKey: ephemeral.publicKeyHex,
      ),
    );
    if (!sent) return;
    final P2pSignal? answer;
    try {
      answer = await session.answer!.future.timeout(answerTimeout);
    } on TimeoutException {
      // Máy kia không trả lời (vừa tắt app): chờ lần sau.
      return;
    }
    if (answer == null || session.isCancelled) return;
    await link.acceptAnswer(answer.sdp!);
    await link.waitOpen(openTimeout);
    final crypto = P2pSessionKeys.derive(
      me: keys,
      peerPubkey: peer,
      myEphemeral: ephemeral,
      peerEphemeralPubkey: answer.ephemeralKey!,
      offerer: true,
      transferId: session.transferId,
      sessionId: sessionId,
      offerSdp: offerSdp,
      answerSdp: answer.sdp!,
    );
    await _sendFile(session, link, crypto, m, blob, Hex.decode(fileKey));
  }

  /// Máy nhận: answer -> mở kênh -> nhận.
  Future<void> _runAnswer(
    _Session session,
    String peer,
    FileMessageRecord m,
    P2pSignal offer,
  ) async {
    final keys = await _loadKeys();
    if (keys == null) return;
    session.sessionId = offer.sessionId;
    final ephemeral = NostrKeyPair.generate(random: _random);
    final link = await session.open(() => _links.create(offerer: false));
    final answerSdp = await link.acceptOffer(offer.sdp!);
    if (session.isCancelled) return;
    final sent = await _send(
      peer,
      P2pSignal(
        type: P2pSignalType.answer,
        transferId: session.transferId,
        sessionId: offer.sessionId,
        sdp: answerSdp,
        ephemeralKey: ephemeral.publicKeyHex,
      ),
    );
    if (!sent) return;
    await link.waitOpen(openTimeout);
    final crypto = P2pSessionKeys.derive(
      me: keys,
      peerPubkey: peer,
      myEphemeral: ephemeral,
      peerEphemeralPubkey: offer.ephemeralKey!,
      offerer: false,
      transferId: session.transferId,
      sessionId: offer.sessionId!,
      offerSdp: offer.sdp!,
      answerSdp: answerSdp,
    );
    await _receiveFile(session, link, crypto, m);
  }

  /// Bước xác nhận khoá phiên: gửi mã của mình, kiểm tra mã của máy kia.
  Future<void> _hello(PeerLink link, FrameQueue frames, P2pSessionKeys crypto, bool offerer) async {
    await link.send(P2pFrames.withBytes(P2pFrames.hello, crypto.helloMac(offerer: offerer)));
    final frame = await frames.next(idleTimeout);
    if (P2pFrames.typeOf(frame) != P2pFrames.hello ||
        !crypto.checkHello(P2pFrames.bodyOf(frame), fromOfferer: !offerer)) {
      // Khoá phiên không khớp: có kẻ đứng giữa, hoặc tín hiệu bị lẫn.
      await _sendQuietly(link, P2pFrames.single(P2pFrames.error, P2pFrames.errorBadHello));
      throw const _Interrupted('Session keys do not match');
    }
  }

  Future<void> _sendFile(
    _Session session,
    PeerLink link,
    P2pSessionKeys crypto,
    FileMessageRecord m,
    File blob,
    Uint8List fileKey,
  ) async {
    final frames = FrameQueue(link.messages);
    RandomAccessFile? raf;
    try {
      await _hello(link, frames, crypto, true);
      await link.send(
        P2pFrames.withBytes(P2pFrames.key, crypto.sealFileKey(fileKey, session.transferId)),
      );
      final resume = await frames.next(idleTimeout);
      if (P2pFrames.typeOf(resume) == P2pFrames.error) throw const _Interrupted('Refused');
      if (P2pFrames.typeOf(resume) != P2pFrames.resume) throw const _Interrupted('No resume');
      final size = await blob.length();
      var offset = P2pFrames.numberOf(resume);
      if (offset < 0 || offset > size) offset = 0;
      var acked = offset;
      session.dataStarted = true;
      _onProgress(m.messageId, FileProgress(FileStep.uploading, size == 0 ? 0 : acked / size));
      raf = await blob.open();
      await raf.setPosition(offset);

      int control(Uint8List frame, int acked) {
        switch (P2pFrames.typeOf(frame)) {
          case P2pFrames.ack:
            return max(acked, P2pFrames.numberOf(frame));
          case P2pFrames.error:
            throw const _Interrupted('Receiver stopped');
        }
        return acked;
      }

      while (offset < size) {
        if (session.isCancelled) throw const _Interrupted('Cancelled');
        for (var f = frames.poll(); f != null; f = frames.poll()) {
          acked = control(f, acked);
        }
        while (offset - acked >= P2pFrames.window) {
          acked = control(await frames.next(idleTimeout), acked);
        }
        final n = min(P2pFrames.maxPayload, size - offset);
        final bytes = await raf.read(n);
        if (bytes.length != n) throw const _Interrupted('Short read');
        await link.send(P2pFrames.dataFrame(offset, bytes));
        offset += n;
        _onProgress(m.messageId, FileProgress(FileStep.uploading, acked / size));
      }
      await link.send(P2pFrames.single(P2pFrames.done));
      while (true) {
        final frame = await frames.next(resultTimeout);
        final type = P2pFrames.typeOf(frame);
        if (type == P2pFrames.result) {
          if (P2pFrames.byteOf(frame) == 1) {
            await _store.updateFileState(m.messageId, FileState.transferred);
            _onIssue(m.messageId, null);
          }
          return;
        }
        acked = control(frame, acked);
        if (size > 0) _onProgress(m.messageId, FileProgress(FileStep.uploading, acked / size));
      }
    } finally {
      await raf?.close();
      await frames.cancel();
    }
  }

  Future<void> _receiveFile(
    _Session session,
    PeerLink link,
    P2pSessionKeys crypto,
    FileMessageRecord m,
  ) async {
    final frames = FrameQueue(link.messages);
    final attachment = m.attachment;
    final hash = attachment.blobSha256!;
    final size = attachment.blobSize ?? HahaFileFormat.encryptedSize(attachment.size);
    final dir = await _blobDirectory();
    await Directory(dir).create(recursive: true);
    final part = File('$dir${Platform.pathSeparator}${session.transferId}.part');
    RandomAccessFile? raf;
    try {
      await _hello(link, frames, crypto, false);
      final keyFrame = await frames.next(idleTimeout);
      if (P2pFrames.typeOf(keyFrame) != P2pFrames.key) throw const _Interrupted('No key');
      final Uint8List fileKey;
      try {
        fileKey = crypto.openFileKey(P2pFrames.bodyOf(keyFrame), session.transferId);
      } on FormatException {
        await _sendQuietly(link, P2pFrames.single(P2pFrames.error, P2pFrames.errorBadKey));
        throw const _Interrupted('Bad key');
      }

      // Gửi tiếp từ chỗ đã có (làm tròn xuống 64 KiB cho chắc).
      var offset = await part.exists() ? await part.length() : 0;
      if (offset > size) offset = 0;
      offset -= offset % (64 * 1024);
      raf = await part.open(mode: FileMode.append);
      await raf.truncate(offset);
      await raf.setPosition(offset);
      await link.send(P2pFrames.withNumber(P2pFrames.resume, offset));
      session.dataStarted = true;
      var received = offset;
      var lastAck = offset;
      _onProgress(m.messageId, FileProgress(FileStep.downloading, size == 0 ? 0 : received / size));

      while (true) {
        if (session.isCancelled) throw const _Interrupted('Cancelled');
        final frame = await frames.next(idleTimeout);
        final type = P2pFrames.typeOf(frame);
        if (type == P2pFrames.done) break;
        if (type == P2pFrames.error) throw const _Interrupted('Sender stopped');
        if (type != P2pFrames.data) continue;
        final at = P2pFrames.numberOf(frame);
        final payload = P2pFrames.payloadOf(frame);
        if (at != received || received + payload.length > size) {
          await _sendQuietly(link, P2pFrames.single(P2pFrames.error, P2pFrames.errorBadData));
          throw const _Interrupted('Bad data');
        }
        await raf.writeFrom(payload);
        received += payload.length;
        if (received - lastAck >= P2pFrames.ackEvery) {
          lastAck = received;
          await link.send(P2pFrames.withNumber(P2pFrames.ack, received));
        }
        _onProgress(m.messageId, FileProgress(FileStep.downloading, received / size));
      }
      await raf.flush();
      await raf.close();
      raf = null;
      await link.send(P2pFrames.withNumber(P2pFrames.ack, received));

      // Kiểm tra cả khối với mã băm trong tin nhắn đã ký.
      _onProgress(m.messageId, const FileProgress(FileStep.verifying, 0));
      final ok = received == size && (await sha256.bind(part.openRead()).first).toString() == hash;
      if (!ok) {
        await _deleteQuietly(part);
        await _store.updateFileState(m.messageId, FileState.corrupted);
        await _sendQuietly(link, P2pFrames.single(P2pFrames.result, 0));
        return;
      }
      final blob = '$dir${Platform.pathSeparator}$hash.blob';
      await part.rename(blob);
      await _store.updateFileState(
        m.messageId,
        FileState.downloaded,
        attachment: attachment.copyWith(fileKey: Hex.encode(fileKey)),
      );
      _onIssue(m.messageId, null);
      await _sendQuietly(link, P2pFrames.single(P2pFrames.result, 1));
      // Cho gói kết quả kịp đi trước khi đóng kết nối.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    } finally {
      await raf?.close();
      await frames.cancel();
    }
  }

  static Future<void> _sendQuietly(PeerLink link, Uint8List frame) async {
    try {
      await link.send(frame);
    } catch (_) {}
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Dọn ở lần khởi động sau.
    }
  }
}

/// Một lần truyền đang chạy.
class _Session {
  _Session(this.transferId, this.peer, this.messageId);

  final String transferId;
  final String peer;
  final String messageId;
  String? sessionId;
  /// Answer của máy nhận; null khi phiên bị huỷ trong lúc chờ.
  Completer<P2pSignal?>? answer;
  PeerLink? _link;
  bool _cancelled = false;
  bool dataStarted = false;
  late Future<void> done;

  bool get isCancelled => _cancelled;

  Future<PeerLink> open(Future<PeerLink> Function() create) async {
    final link = await create();
    _link = link;
    if (_cancelled) {
      await link.close();
      throw const PeerLinkException(PeerLinkFailure.closed);
    }
    return link;
  }

  void cancel() {
    _cancelled = true;
    final pending = answer;
    if (pending != null && !pending.isCompleted) pending.complete(null);
    unawaited(closeLink());
  }

  Future<void> closeLink() async {
    final link = _link;
    _link = null;
    try {
      await link?.close();
    } catch (_) {}
  }
}

/// Lần truyền bị ngắt giữa chừng (bên kia dừng, khoá không khớp...).
class _Interrupted implements Exception {
  const _Interrupted(this.reason);

  final String reason;

  @override
  String toString() => 'Interrupted: $reason';
}
