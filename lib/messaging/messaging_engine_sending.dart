part of 'messaging_engine.dart';

/// Sending texts, key confirmations and files: saved as pending, then
/// published in the background (1 tick on a relay OK, failed after the
/// send timeout, retry with the same rumor).
extension _Sending on MessagingEngine {
  /// Saves [text] for [peerPubkey] as pending and returns the message id at
  /// once; publishing happens in the background. Throws [ArgumentError] for
  /// an invalid key, an empty text or a text too long to be gift-wrapped.
  Future<String> _sendText(String peerPubkey, String text, {String? replyTo}) async {
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw ArgumentError(l10n.invalidPublicKey);
    if (text.trim().isEmpty) throw ArgumentError(l10n.emptyMessage);

    return _saveAndDeliver(peer, NostrKinds.chatMessage, text, replyTo: replyTo);
  }

  /// 26/11/2026: our reaction [emoji] to [messageId] (empty takes it back).
  /// Saved at once; the kind 7 rumor goes in a gift wrap like a text, and
  /// waits in memory for the next connection when it cannot go out now.
  Future<void> _sendReaction(String peerPubkey, String messageId, String emoji) async {
    final peer = _checkPeer(peerPubkey);
    if (!Hex.isLowercase(messageId, 64)) throw ArgumentError(l10n.messageNotFound);
    if (!isValidReaction(emoji)) throw ArgumentError(l10n.messageNotFound);
    final saved = await _store.setReaction(peer, messageId, emoji, mine: true);
    if (!saved) throw ArgumentError(l10n.messageNotFound);
    final rumor = NostrEvent.rumor(
      pubkey: _keys.publicKeyHex,
      kind: NostrKinds.reaction,
      tags: <List<String>>[
        <String>['e', messageId],
        <String>['p', peer],
      ],
      content: emoji,
      createdAt: _nowSeconds(),
    );
    final key = '$peer:$messageId';
    _pendingReactions[key] = rumor;
    await _flushReaction(key, _generation);
  }

  /// Sends the pending reaction [key]; it stays pending when no relay took it.
  Future<void> _flushReaction(String key, int generation) async {
    final rumor = _pendingReactions[key];
    if (rumor == null || !_isCurrent(generation)) return;
    final peer = key.substring(0, key.indexOf(':'));
    try {
      if (await sendRumor(peer, rumor) && identical(_pendingReactions[key], rumor)) {
        _pendingReactions.remove(key);
      }
    } catch (_) {
      // Tried again at the next connection.
    }
  }

  /// Module 3: gửi cho [peerPubkey] thông báo "đã xác nhận khoá" (người dùng
  /// vừa quét mã QR của người đó, hoặc bật "Đã xác minh" trong hồ sơ).
  ///
  /// Rumor kind 1815, nội dung rỗng, thẻ p là khoá vừa được xác nhận. Đi
  /// đúng đường của tin nhắn chữ: lưu "đang gửi" rồi gửi trong nền, 1 tích
  /// khi relay nhận, 2 tích khi máy người kia nhận, quá 30 giây thì lỗi và
  /// gửi lại được. Trả về id của tin. Ném [ArgumentError] khi khoá sai.
  Future<String> _sendKeyConfirmation(String peerPubkey) async {
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw ArgumentError(l10n.invalidPublicKey);
    if (peer == _keys.publicKeyHex) throw ArgumentError(l10n.thisIsYourOwnKey2);
    return _saveAndDeliver(
      peer,
      NostrKinds.hahaKeyConfirmation,
      '',
      notice: ChatNotice.keyConfirmed,
    );
  }

  /// Builds the rumor (p tag, our nickname), saves it as pending and sends it
  /// in the background. Returns the message id at once.
  Future<String> _saveAndDeliver(
    String peer,
    int kind,
    String content, {
    ChatNotice notice = ChatNotice.none,
    String? replyTo,
  }) async {
    final tags = <List<String>>[
      <String>['p', peer],
      // NIP-10 style reply marker (26/11/2026), inside the encryption only.
      if (replyTo != null && Hex.isLowercase(replyTo, 64)) <String>['e', replyTo, '', 'reply'],
    ];
    final nickname = _cleanNickname(_nickname?.call());
    if (nickname != null) tags.add(<String>[hahaNameTag, nickname]);

    var createdAt = _nowSeconds();
    NostrEvent rumor() => NostrEvent.rumor(
      pubkey: _keys.publicKeyHex,
      kind: kind,
      tags: tags,
      content: content,
      createdAt: createdAt,
    );
    var event = rumor();
    if (!GiftWrap.fitsInWrap(event)) throw ArgumentError(l10n.messageTooLong);
    // The same text twice in the same second would get the same id.
    while (await _store.getOutgoing(event.id) != null) {
      createdAt++;
      event = rumor();
    }

    await _store.saveOutgoing(
      OutgoingRecord(
        messageId: event.id,
        peerPubkey: peer,
        text: content,
        createdAt: _fromSeconds(createdAt),
        rumorJson: jsonEncode(event.toJson()),
        notice: notice,
        replyTo: replyTo != null && Hex.isLowercase(replyTo, 64) ? replyTo : null,
      ),
    );
    if (_running) unawaited(_deliver(event.id, _generation));
    return event.id;
  }

  /// Module 7: gửi tin nhắn file cho một khối đã mã hoá xong, chờ gửi thẳng.
  ///
  /// [draftId] là bản nháp mà dịch vụ truyền file đã tạo lúc người dùng bấm
  /// gửi (tin nhắn "đang chuẩn bị"). Hàm này tạo rumor kind 15 (các thẻ theo
  /// [FileMessageCodec]: tên, kích thước, mã băm, mã lần truyền, hạn; KHÔNG
  /// có khoá file), đổi bản nháp thành tin nhắn thật rồi gửi như tin nhắn
  /// chữ: chờ relay trả OK (1 tích), quá 30 giây thì báo lỗi và người dùng
  /// gửi lại được. Bản thân file đi thẳng giữa hai máy sau đó (`lib/p2p/`).
  ///
  /// Giờ gửi là [createdAt] (lúc bấm gửi), nên tin nhắn giữ nguyên chỗ trong
  /// cuộc trò chuyện dù mã hoá mất vài phút. Trả về id mới, hoặc null khi
  /// bản nháp không còn (người dùng đã huỷ hoặc xoá dữ liệu): không gửi gì.
  Future<String?> _sendFile(
    String draftId,
    String peerPubkey,
    FileAttachment attachment,
    DateTime createdAt,
  ) async {
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw ArgumentError(l10n.invalidPublicKey);
    if (!attachment.isDirect || attachment.transferId == null) {
      throw ArgumentError(l10n.theFileIsNotReadyTo);
    }
    final content = FileMessageCodec.contentFor(attachment);

    final tags = <List<String>>[
      <String>['p', peer],
      ...FileMessageCodec.tagsFor(attachment),
    ];
    final nickname = _cleanNickname(_nickname?.call());
    if (nickname != null) tags.add(<String>[hahaNameTag, nickname]);

    var created = createdAt.millisecondsSinceEpoch ~/ 1000;
    NostrEvent rumor() => NostrEvent.rumor(
      pubkey: _keys.publicKeyHex,
      kind: NostrKinds.fileMessage,
      tags: tags,
      content: content,
      createdAt: created,
    );
    var event = rumor();
    if (!GiftWrap.fitsInWrap(event)) throw ArgumentError(l10n.fileInformationTooLong);
    while (await _store.getOutgoing(event.id) != null) {
      created++;
      event = rumor();
    }

    final completed = await _store.completeOutgoingFile(
      draftId,
      OutgoingRecord(
        messageId: event.id,
        peerPubkey: peer,
        text: content,
        createdAt: _fromSeconds(created),
        rumorJson: jsonEncode(event.toJson()),
      ),
      attachment,
    );
    if (!completed) return null;
    if (_running) unawaited(_deliver(event.id, _generation));
    return event.id;
  }

  /// Sends a failed message again (same rumor, so the same message id).
  Future<void> _retry(String messageId) async {
    final record = await _store.getOutgoing(messageId);
    // Failed: the same rumor in a new wrap; the receiver drops it if it had
    // the message after all.
    if (record == null || !record.status.canRetry) return;
    await _store.updateOutgoingStatus(messageId, MessageStatus.pending);
    if (_running) unawaited(_deliver(messageId, _generation));
  }

  // --- sending ---

  Future<void> _resendPending(int generation) async {
    try {
      final pending = await _store.pendingOutgoing();
      for (final record in pending) {
        if (!_isCurrent(generation)) return;
        unawaited(_deliver(record.messageId, generation));
      }
    } catch (_) {
      // Tried again on the next reconnect.
    }
  }

  Future<void> _deliver(String messageId, int generation) async {
    final inFlight = _inFlight;
    if (!_isCurrent(generation) || !inFlight.add(messageId)) return;
    try {
      final record = await _store.getOutgoing(messageId);
      if (record == null || record.status != MessageStatus.pending) return;
      if (!_isCurrent(generation)) return;
      final elapsed = Stopwatch()..start();
      final decoded = jsonDecode(record.rumorJson);
      if (decoded is! Map<String, dynamic>) throw const FormatException('Bad rumor JSON');
      final rumor = NostrEvent.fromJson(decoded);
      final inbox = await _peerInboxRelays(record.peerPubkey, generation);
      final pool = _pool;
      if (!_isCurrent(generation) || pool == null) return;
      final wrap = await _wrapFor(record.peerPubkey, rumor, generation);
      final remaining = _sendTimeout - elapsed.elapsed;
      final accepted =
          remaining > Duration.zero &&
          await pool.publish(wrap, extraRelays: inbox, timeout: remaining);
      if (!_isCurrent(generation)) return;
      await _store.updateOutgoingStatus(
        messageId,
        accepted ? MessageStatus.sent : MessageStatus.failed,
      );
    } catch (_) {
      // A stored rumor that cannot be wrapped will never go out.
      if (_isCurrent(generation)) {
        try {
          await _store.updateOutgoingStatus(messageId, MessageStatus.failed);
        } catch (_) {}
      }
    } finally {
      inFlight.remove(messageId);
    }
  }
}
