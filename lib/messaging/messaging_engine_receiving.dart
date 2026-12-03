part of 'messaging_engine.dart';

/// Receiving: the inbox subscription, unwrapping, NIP-09
/// deletion of read wraps and module 7 signals.
extension _Receiving on MessagingEngine {
  // --- receiving ---

  /// The inbox filter from [lastSync]: back by [inboxLookbackSeconds] for
  /// the randomised timestamps, but never further back than the
  /// [receiveWindow] (plus the clock skew margin): older wraps are not
  /// read any more, even after a long time offline.
  RelayFilters _inboxFilters(int lastSync) {
    final now = _nowSeconds();
    final base = lastSync > 0 ? min(lastSync, now) : now;
    final oldest =
        now - MessagingEngine.receiveWindow.inSeconds - MessagingEngine.maxClockSkew.inSeconds;
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'kinds': <int>[NostrKinds.giftWrap],
        // 28/11/2026: our npub and our daily receive keys of every session.
        '#p': _inboxAddresses(),
        'since': max(base - MessagingEngine.inboxLookbackSeconds, oldest),
      },
    ];
  }

  List<String> _inboxAddresses() =>
      _addressKeys.isEmpty ? <String>[_keys.publicKeyHex] : _addressKeys.keys.toList();

  /// Module 7: signaling for direct file transfers. Ephemeral wraps are
  /// never stored, so only the ones sent from now on arrive.
  RelayFilters _signalFilters() => <Map<String, dynamic>>[
    <String, dynamic>{
      'kinds': <int>[NostrKinds.ephemeralGiftWrap],
      '#p': _inboxAddresses(),
      'since': _nowSeconds() - 60,
    },
  ];

  /// True when [wrap] is outside the receive window: older than
  /// [receiveWindow] (plus [maxClockSkew]) or past its NIP-40 expiration
  /// (NIP-40: clients should ignore expired events).
  bool _isOutsideReceiveWindow(NostrEvent wrap) {
    final now = _nowSeconds();
    final oldest =
        now - MessagingEngine.receiveWindow.inSeconds - MessagingEngine.maxClockSkew.inSeconds;
    if (wrap.createdAt < oldest) return true;
    final expiration = GiftWrap.expirationOf(wrap);
    return expiration != null && expiration <= now;
  }

  Future<void> _saveInboxSync(int syncedAt, int generation) async {
    if (!_isCurrent(generation)) return;
    await _store.setLastInboxSync(syncedAt);
  }

  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) async {
      try {
        await task();
      } catch (_) {
        // One bad event must not stop the queue.
      }
    });
  }

  Future<void> _handleWrap(NostrEvent wrap, int generation) async {
    if (!_isCurrent(generation) || wrap.kind != NostrKinds.giftWrap) return;
    // Wraps for someone else (a misbehaving relay) are not even recorded.
    if (!wrap.tagValues('p').any(_addressKeys.containsKey) &&
        !wrap.tagValues('p').contains(_keys.publicKeyHex)) {
      return;
    }
    // Receive window (72 h) and NIP-40 expiry: checked before any database
    // read or signature check, so old wraps a relay still holds cost nothing.
    if (isOutsideReceiveWindow(wrap)) return;
    if (await _store.isEventProcessed(wrap.id)) return;
    if (!_isCurrent(generation)) return;
    // A copy with a broken signature is not recorded: the real wrap, with
    // the same id, may still come from another relay.
    if (wrap.sig == null || !wrap.verify()) return;
    final NostrEvent rumor;
    final String sender;
    final NostrKeyPair? wrapKey;
    try {
      // Throws for a wrap of another Nostr app too (standard NIP-44), and
      // since 28/11/2026 for any seal that is not a Double Ratchet message.
      (rumor, sender, wrapKey) = await _openWrap(wrap, generation);
    } on FormatException {
      if (_isCurrent(generation)) await _store.markEventProcessed(wrap.id);
      return;
    }
    if (sender != _keys.publicKeyHex && !await _store.isBlocked(sender)) {
      if (!_isCurrent(generation)) return;
      switch (rumor.kind) {
        case NostrKinds.chatMessage:
          await _onChatMessage(rumor, sender, wrap.createdAt, generation);
        case NostrKinds.fileMessage:
          // Module 2: đọc thông tin file; tin không có link thì bỏ qua.
          var file = FileMessageCodec.parse(rumor);
          // Module 6: chỉ nhận file của bạn bè; file của người khác vẫn hiện
          // (để người dùng biết) nhưng không bao giờ được tải về.
          if (file != null &&
              file.state == FileState.waiting &&
              (await _store.friendOf(sender)).state != FriendState.friends) {
            file = ParsedFileMessage(file.attachment, FileState.notFriends);
          }
          if (file != null) {
            await _onChatMessage(rumor, sender, wrap.createdAt, generation, file: file);
          }
        case NostrKinds.reaction:
          await _onReaction(rumor, sender);
        case NostrKinds.hahaKeyConfirmation:
          await _onKeyConfirmation(rumor, sender, wrap.createdAt, generation);
        case NostrKinds.hahaFriendRequest:
        case NostrKinds.hahaFriendAccept:
        case NostrKinds.hahaFriendDecline:
        case NostrKinds.hahaFriendRemove:
          await _onFriendMessage(rumor, sender, wrap.createdAt, generation);
        default:
          // Module 4: group invites.
          final handler = _rumorHandlers[rumor.kind];
          if (handler != null) await handler(rumor, sender);
      }
    }
    if (!_isCurrent(generation)) return;
    await _store.markEventProcessed(wrap.id);
    // Saved (or deliberately ignored, for example a blocked sender): the
    // relays no longer need to keep the wrap. Only after the store wrote it,
    // so a crash before this point leaves the wrap on the relays to be read
    // again.
    if (wrapKey != null) unawaited(_requestDeletion(wrap, wrapKey, generation));
  }

  /// NIP-09: asks every connected relay to delete [wrap] at once, with a
  /// kind-5 event signed by the wrap's one-time key [wrapKey] (the only key
  /// a relay accepts a deletion from). Fire and forget: a relay that does
  /// not support NIP-09, or misses the request, still drops the wrap at its
  /// NIP-40 expiry. Relays of the sender that we do not use never get it
  /// (connecting to them would tell a stranger our IP address); they keep
  /// the wrap until it expires.
  Future<void> _requestDeletion(NostrEvent wrap, NostrKeyPair wrapKey, int generation) async {
    try {
      final pool = _pool;
      if (!_isCurrent(generation) || pool == null) return;
      final deletion = GiftWrap.deletionFor(wrap, wrapKey, now: _clock());
      await pool.publish(deletion, timeout: _sendTimeout);
    } catch (_) {
      // Best effort, see above.
    }
  }

  /// Module 7: một gói tín hiệu (kind 21059). Kiểm tra chữ ký, mở gói, chỉ
  /// nhận rumor kind 1822 của người không bị chặn, mới gửi (chặn phát lại).
  Future<void> _handleSignalWrap(NostrEvent wrap, int generation) async {
    try {
      if (!_isCurrent(generation) || wrap.kind != NostrKinds.ephemeralGiftWrap) return;
      if (!wrap.tagValues('p').any(_addressKeys.containsKey)) return;
      if (_seenSignals.contains(wrap.id)) return;
      if (wrap.sig == null || !wrap.verify()) return;
      _seenSignals.add(wrap.id);
      if (_seenSignals.length > 512) _seenSignals.remove(_seenSignals.first);
      final (rumor, sender, _) = await _openWrap(
        wrap,
        generation,
        kind: NostrKinds.ephemeralGiftWrap,
      );
      if (rumor.kind != NostrKinds.hahaFileSignal || sender == _keys.publicKeyHex) return;
      final others = _otherMembers(rumor, sender);
      if (others.length != 1 || others.first != _keys.publicKeyHex) return;
      final age = _nowSeconds() - rumor.createdAt;
      if (age.abs() > MessagingEngine.maxSignalAge.inSeconds) return;
      if (await _store.isBlocked(sender) || !_isCurrent(generation)) return;
      if (!_signalController.isClosed) {
        _signalController.add(
          IncomingSignal(senderPubkey: sender, content: rumor.content, createdAt: rumor.createdAt),
        );
      }
    } catch (_) {
      // A bad signal is dropped.
    }
  }

  /// Module 3: [sender] đã xác nhận khoá của mình. Chỉ nhận khi thẻ p duy
  /// nhất của thông báo là khoá của mình: thông báo nói về khoá của người
  /// khác (hoặc không nói khoá nào) bị bỏ qua. Sau đó lưu, báo và gửi biên
  /// nhận như một tin nhắn chữ.
  Future<void> _onKeyConfirmation(
    NostrEvent rumor,
    String sender,
    int wrapCreatedAt,
    int generation,
  ) async {
    final others = _otherMembers(rumor, sender);
    if (others.length != 1 || others.first != _keys.publicKeyHex) return;
    await _onChatMessage(rumor, sender, wrapCreatedAt, generation, notice: ChatNotice.keyConfirmed);
  }

  /// A kind-14 text, with [file] a kind-15 file message, or with [notice] a
  /// key confirmation or friend message: all are saved and notified the same
  /// way (28/11/2026: no receipt is sent back). True when it was saved now
  /// (false for a copy already stored, or a message that is ignored).
  Future<bool> _onChatMessage(
    NostrEvent rumor,
    String sender,
    int wrapCreatedAt,
    int generation, {
    ParsedFileMessage? file,
    ChatNotice notice = ChatNotice.none,
  }) async {
    // Group messages (a third member) are not supported yet.
    final others = _otherMembers(rumor, sender);
    if (others.length > 1 || (others.isNotEmpty && others.first != _keys.publicKeyHex)) {
      return false;
    }
    // A notice has no text: whatever its content says is not shown.
    final text = notice == ChatNotice.none ? rumor.content : '';
    if (notice == ChatNotice.none && text.trim().isEmpty) return false;

    final nowSeconds = _nowSeconds();
    var sentAt = rumor.createdAt;
    if (sentAt > nowSeconds + MessagingEngine.maxClockSkew.inSeconds) sentAt = nowSeconds;
    if (sentAt < 0) sentAt = 0;
    final createdAt = _fromSeconds(sentAt);
    final nickname = _cleanNickname(rumor.tagValue(hahaNameTag));
    final countAsUnread = _openChat != sender;

    final saved = await _store.saveIncoming(
      IncomingRecord(
        messageId: rumor.id,
        peerPubkey: sender,
        text: text,
        createdAt: createdAt,
        peerNickname: nickname,
        attachment: file?.attachment,
        fileState: file?.state ?? FileState.none,
        notice: notice,
        replyTo: notice == ChatNotice.none ? replyTargetOf(rumor) : null,
      ),
      countAsUnread: countAsUnread,
    );
    if (saved && !_incomingController.isClosed) {
      _incomingController.add(
        IncomingMessage(
          peerPubkey: sender,
          messageId: rumor.id,
          text: text,
          createdAt: createdAt,
          peerNickname: nickname,
          countedAsUnread: countAsUnread,
          attachment: file?.attachment,
          notice: notice,
        ),
      );
    }
    return saved;
  }

  /// 26/11/2026: [sender]'s reaction (kind 7) to a message of our chat with
  /// them. No receipt, no notification.
  Future<void> _onReaction(NostrEvent rumor, String sender) async {
    final others = _otherMembers(rumor, sender);
    if (others.length != 1 || others.first != _keys.publicKeyHex) return;
    final messageId = rumor.tagValue('e');
    if (messageId == null || !Hex.isLowercase(messageId, 64)) return;
    final emoji = rumor.content.trim();
    if (!isValidReaction(emoji)) return;
    await _store.setReaction(sender, messageId, emoji, mine: false);
  }
}

/// 26/11/2026: the message a rumor answers: its `e` tag marked "reply", else
/// its first `e` tag (64 lowercase hex), else null.
String? replyTargetOf(NostrEvent rumor) {
  String? first;
  for (final tag in rumor.tags) {
    if (tag.length < 2 || tag[0] != 'e') continue;
    final id = tag[1].trim().toLowerCase();
    if (!Hex.isLowercase(id, 64)) continue;
    if (tag.length >= 4 && tag[3] == 'reply') return id;
    first ??= id;
  }
  return first;
}
