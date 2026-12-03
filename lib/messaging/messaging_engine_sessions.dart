part of 'messaging_engine.dart';

/// 28/11/2026: PQXDH + Double Ratchet sessions, published prekey bundles and
/// the per-contact daily receive keys (`lib/nostr/crypto/ratchet.dart`).
///
/// Every private wrap (messages, friend and key notices, group invites,
/// file signals) now carries a Double Ratchet message inside its seal.
/// There is no fallback to the old static encryption: a contact without a
/// published prekey bundle cannot be written to (the message fails and can
/// be retried), so a relay that hides bundles cannot downgrade a chat.
///
/// Addresses: a wrap's `p` tag is the recipient's receive key for us that
/// UTC day ([RatchetSession.peerInboxKey]); only the first messages of a
/// session we started (before the contact answered) go to their npub. We
/// listen on our npub plus our receive keys of every session for the days
/// `today - 3 .. today + 1` (the 72-hour window and clock skew).
extension _Sessions on MessagingEngine {
  int _today() => Ratchet.dayOf(_nowSeconds());

  /// Loads (or makes) our prekeys and every saved session. Runs at start,
  /// before the inbox is opened.
  Future<void> _loadCrypto() async {
    final now = _nowSeconds();
    OwnPrekeys prekeys;
    final saved = await _store.readState('prekeys:own');
    final savedJson = saved == null ? null : jsonDecode(saved) as Map<String, dynamic>;
    // Prekeys belong to one identity (a new identity after a wipe gets new
    // ones even if old rows were left behind).
    if (savedJson == null || (savedJson['me'] != null && savedJson['me'] != _keys.publicKeyHex)) {
      prekeys = OwnPrekeys.fresh(now);
      await _store.writeState('prekeys:own', _prekeysJson(prekeys));
    } else {
      prekeys = OwnPrekeys.fromJson(savedJson);
      if (prekeys.rotateIfDue(now) || savedJson['me'] == null) {
        await _store.writeState('prekeys:own', _prekeysJson(prekeys));
      }
    }
    _prekeys = prekeys;
    _sessions.clear();
    _activeSession.clear();
    for (final v in await _store.readStateGroup('session')) {
      try {
        final s = RatchetSession.fromJson(jsonDecode(v) as Map<String, dynamic>);
        if (s.involves(_keys.publicKeyHex)) _sessions[s.id] = s;
      } catch (_) {
        // A damaged row is dropped (the contact starts a new session).
      }
    }
    for (final v in await _store.readStateGroup('active')) {
      final j = jsonDecode(v) as Map<String, dynamic>;
      _activeSession[j['peer'] as String] = j['sid'] as String;
    }
    await _pruneSessions(now);
    _rebuildAddresses();
  }

  /// Drops sessions that are not in use and have been quiet for longer than
  /// the receive window: nothing can still arrive for them. Old message
  /// keys kept for lost messages go after the same time.
  Future<void> _pruneSessions(int now) async {
    final keep = _activeSession.values.toSet();
    final limit = MessagingEngine.receiveWindow.inSeconds + MessagingEngine.maxClockSkew.inSeconds;
    for (final s in _sessions.values.toList()) {
      if (!keep.contains(s.id) && now - s.lastUsedAt > limit) {
        _sessions.remove(s.id);
        await _store.writeState('session:${s.id}', null);
      } else {
        s.pruneSkipped(now);
      }
    }
  }

  String _prekeysJson(OwnPrekeys p) =>
      jsonEncode(<String, dynamic>{...p.toJson(), 'me': _keys.publicKeyHex});

  NostrKeyPair _cachedInboxKey(RatchetSession s, int day, {required bool mine}) {
    final key = '${s.id}:$day:$mine';
    return _inboxKeyCache.putIfAbsent(key, () => mine ? s.myInboxKey(day) : s.peerInboxKey(day));
  }

  void _rebuildAddresses() {
    final day = _today();
    final keys = <String, NostrKeyPair>{_keys.publicKeyHex: _keys};
    for (final s in _sessions.values) {
      for (var d = day - 3; d <= day + 1; d++) {
        final k = _cachedInboxKey(s, d, mine: true);
        keys[k.publicKeyHex] = k;
      }
    }
    _addressKeys = keys;
    _addressDay = day;
    if (_inboxKeyCache.length > 4096) _inboxKeyCache.clear();
  }

  /// Our receive keys changed (a new session, or a new day): the inbox and
  /// signal subscriptions now ask for the new set.
  Future<void> _onAddressesChanged(int generation) async {
    _rebuildAddresses();
    final pool = _pool;
    if (pool == null || !_isCurrent(generation)) return;
    final inboxSub = _inboxSubId;
    if (inboxSub != null) {
      var lastSync = 0;
      try {
        lastSync = await _store.lastInboxSync();
      } catch (_) {}
      if (!_isCurrent(generation)) return;
      pool.resubscribe(inboxSub, _inboxFilters(lastSync));
    }
    final signalSub = _signalSubId;
    if (signalSub != null) pool.resubscribe(signalSub, _signalFilters());
  }

  /// Runs [task] while no other task for [peer] runs: a session must never
  /// be used by two sends or receives at once.
  Future<T> _withPeerLock<T>(String peer, Future<T> Function() task) {
    final previous = _peerLocks[peer] ?? Future<void>.value();
    final done = Completer<void>();
    _peerLocks[peer] = done.future;
    return previous.then((_) => task()).whenComplete(() {
      done.complete();
      if (identical(_peerLocks[peer], done.future)) _peerLocks.remove(peer);
    });
  }

  Future<void> _saveSession(RatchetSession s) =>
      _store.writeState('session:${s.id}', jsonEncode(s.toJson()));

  Future<void> _setActive(String peer, String sid) async {
    if (_activeSession[peer] == sid) return;
    _activeSession[peer] = sid;
    await _store.writeState('active:$peer', jsonEncode(<String, String>{'peer': peer, 'sid': sid}));
  }

  /// After a message from [peer] opened in [s]: which session we send in.
  /// Our own session the contact never answered gives way to theirs; of two
  /// working sessions both phones keep the one with the smaller id, so they
  /// end up in the same one.
  Future<void> _chooseActive(String peer, RatchetSession s) async {
    final current = _sessions[_activeSession[peer]];
    if (current == null ||
        current.id == s.id ||
        !current.confirmed ||
        !current.canSend ||
        s.id.compareTo(current.id) < 0) {
      await _setActive(peer, s.id);
    }
  }

  RatchetSession? _sendingSession(String peer) {
    final active = _sessions[_activeSession[peer]];
    if (active != null && active.canSend && active.peer == peer) return active;
    RatchetSession? best;
    for (final s in _sessions.values) {
      if (s.peer != peer || !s.canSend) continue;
      if (best == null || s.lastUsedAt > best.lastUsedAt) best = s;
    }
    return best;
  }

  /// Seals [rumor] for [peer] in a Double Ratchet message and gift-wraps it
  /// to [peer]'s receive key for us (or their npub while our new session is
  /// unanswered). Starts a session (PQXDH) when there is none. Throws
  /// [NoPrekeyBundleException] when [peer] has published no prekey bundle.
  Future<NostrEvent> _wrapFor(
    String peer,
    NostrEvent rumor,
    int generation, {
    int kind = NostrKinds.giftWrap,
    bool randomizeTimestamps = true,
    bool shareWrapKey = true,
    bool expires = true,
    DateTime? now,
  }) {
    return _withPeerLock(peer, () async {
      var session = _sendingSession(peer);
      var created = false;
      if (session == null) {
        final bundle = await _peerBundle(peer, generation);
        if (bundle == null) throw const NoPrekeyBundleException();
        session = Ratchet.initiate(me: _keys, bundle: bundle, nowSeconds: _nowSeconds());
        _sessions[session.id] = session;
        await _setActive(peer, session.id);
        created = true;
      }
      final message = session.encrypt(
        Uint8List.fromList(utf8.encode(jsonEncode(rumor.toJson()))),
        nowSeconds: _nowSeconds(),
      );
      await _saveSession(session);
      if (created) unawaited(_onAddressesChanged(generation));
      final address = session.confirmed
          ? _cachedInboxKey(session, _today(), mine: false).publicKeyHex
          : peer;
      return GiftWrap.sealAndWrap(
        sealPlaintext: message.encode(),
        sender: _keys,
        recipientIdentity: peer,
        address: address,
        now: now ?? _clock(),
        kind: kind,
        randomizeTimestamps: randomizeTimestamps,
        shareWrapKey: shareWrapKey,
        expires: expires,
      );
    });
  }

  /// Opens [wrap] (addressed to our npub or one of our receive keys): the
  /// seal, then its Double Ratchet message (answering a new session's
  /// PQXDH init when needed). Throws [FormatException] for anything that
  /// is not a valid HaHa message for us, including the old static format.
  Future<(NostrEvent, String, NostrKeyPair?)> _openWrap(
    NostrEvent wrap,
    int generation, {
    int kind = NostrKinds.giftWrap,
  }) async {
    NostrKeyPair? addressKey;
    for (final p in wrap.tagValues('p')) {
      addressKey = _addressKeys[p];
      if (addressKey != null) break;
    }
    if (addressKey == null) throw const FormatException('Not addressed to us');
    final opened = GiftWrap.openSeal(
      wrap,
      addressKey: addressKey,
      identity: _keys,
      wrapVerified: true,
      kind: kind,
    );
    final message = RatchetMessage.tryDecode(opened.plaintext);
    if (message == null) throw const FormatException('Not a Double Ratchet message');
    final sender = opened.sender;
    final plain = await _withPeerLock(sender, () async {
      final now = _nowSeconds();
      var session = _sessions[message.sessionId];
      var created = false;
      if (session != null && session.peer != sender) {
        throw const FormatException('Session of another contact');
      }
      if (session == null) {
        final init = message.init;
        final prekeys = _prekeys;
        if (init == null || prekeys == null) throw const FormatException('Unknown session');
        try {
          session = Ratchet.respond(
            me: _keys,
            peer: sender,
            sessionId: message.sessionId,
            init: init,
            prekeys: prekeys,
            nowSeconds: now,
          );
        } on ArgumentError {
          throw const FormatException('Unusable session init');
        }
        created = true;
      }
      final wasConfirmed = session.confirmed;
      final out = session.decrypt(message, nowSeconds: now);
      _sessions[session.id] = session;
      await _saveSession(session);
      await _chooseActive(sender, session);
      if (created || !wasConfirmed) unawaited(_onAddressesChanged(generation));
      return out;
    });
    final decoded = jsonDecode(utf8.decode(plain));
    if (decoded is! Map<String, dynamic>) throw const FormatException('Not a rumor');
    final inner = NostrEvent.fromJson(decoded);
    final rumor = NostrEvent(
      id: inner.id,
      pubkey: inner.pubkey,
      createdAt: inner.createdAt,
      kind: inner.kind,
      tags: inner.tags,
      content: inner.content,
    );
    if (rumor.pubkey != sender) throw const FormatException('Rumor author differs from the seal');
    if (!rumor.verify()) throw const FormatException('Rumor id does not match its content');
    return (rumor, sender, opened.wrapKey);
  }

  // --- prekey bundles ---------------------------------------------------------

  /// Daily prekey rotation while the app runs (also done at every start).
  Future<void> _rotatePrekeysIfDue(int generation) async {
    final prekeys = _prekeys;
    if (prekeys == null || !_isCurrent(generation)) return;
    if (!prekeys.rotateIfDue(_nowSeconds())) return;
    await _store.writeState('prekeys:own', _prekeysJson(prekeys));
    await _publishBundleIfNeeded(generation);
  }

  /// Publishes our prekey bundle (replaceable kind [PrekeyBundle.kind]) when
  /// the current one was never accepted by a relay, or every 3 days.
  Future<void> _publishBundleIfNeeded(int generation) async {
    final prekeys = _prekeys;
    final pool = _pool;
    if (prekeys == null || pool == null || !_isCurrent(generation)) return;
    final bundle = prekeys.bundle(_keys.publicKeyHex);
    final now = _nowSeconds();
    final saved = await _store.readState('prekeys:published');
    if (saved != null) {
      final j = jsonDecode(saved) as Map<String, dynamic>;
      if (j['spk'] == bundle.signedPrekeyId &&
          j['who'] == _keys.publicKeyHex &&
          now - (j['at'] as int) < 3 * 86400) {
        _markBundlePublished();
        return;
      }
    }
    final event = NostrEvent.signed(
      keys: _keys,
      kind: PrekeyBundle.kind,
      tags: const <List<String>>[],
      content: bundle.encodeContent(),
      createdAt: now,
    );
    for (var attempt = 0; attempt < 5 && _isCurrent(generation); attempt++) {
      if (await pool.publish(event, timeout: _sendTimeout)) {
        await _store.writeState(
          'prekeys:published',
          jsonEncode(<String, Object>{
            'spk': bundle.signedPrekeyId,
            'who': _keys.publicKeyHex,
            'at': now,
          }),
        );
        _markBundlePublished();
        return;
      }
      await Future<void>.delayed(Duration(seconds: 2 << attempt));
    }
  }

  void _markBundlePublished() {
    if (!_bundlePublished.isCompleted) _bundlePublished.complete();
  }

  /// [peer]'s prekey bundle: cached for a day, else asked from the relays
  /// (several tries over a few seconds: a contact may have just come
  /// online). Null when none is found.
  Future<PrekeyBundle?> _peerBundle(String peer, int generation) async {
    final cached = await _store.readState('bundle:$peer');
    final now = _nowSeconds();
    if (cached != null) {
      final j = jsonDecode(cached) as Map<String, dynamic>;
      // Prekeys change daily: a bundle is trusted for 12 hours.
      if (now - (j['fetched'] as int) < 12 * 3600) {
        try {
          return PrekeyBundle.fromContent(peer, j['content'] as String, j['created'] as int);
        } on FormatException {
          // Asked again below.
        }
      }
    }
    final running = _bundleLookups[peer];
    if (running != null) return running;
    final lookup = _lookupBundle(peer, generation);
    _bundleLookups[peer] = lookup;
    try {
      return await lookup;
    } finally {
      _bundleLookups.remove(peer);
    }
  }

  Future<PrekeyBundle?> _lookupBundle(String peer, int generation) async {
    for (var attempt = 0; attempt < 4; attempt++) {
      final pool = _pool;
      if (pool == null || !_isCurrent(generation)) return null;
      final result = await pool.query(<Map<String, dynamic>>[
        <String, dynamic>{
          'kinds': <int>[PrekeyBundle.kind],
          'authors': <String>[peer],
          'limit': 1,
        },
      ], timeout: MessagingEngine.inboxLookupTimeout);
      NostrEvent? newest;
      for (final e in result.events) {
        if (e.kind != PrekeyBundle.kind || e.pubkey != peer) continue;
        if (newest == null || e.createdAt > newest.createdAt) newest = e;
      }
      if (newest != null) {
        try {
          final bundle = PrekeyBundle.fromContent(peer, newest.content, newest.createdAt);
          await _store.writeState(
            'bundle:$peer',
            jsonEncode(<String, Object>{
              'fetched': _nowSeconds(),
              'created': newest.createdAt,
              'content': newest.content,
            }),
          );
          return bundle;
        } on FormatException {
          return null;
        }
      }
      await Future<void>.delayed(Duration(milliseconds: 500 * (attempt + 1)));
    }
    return null;
  }
}

/// A message cannot be sent: the contact has published no prekey bundle
/// (a HaHa version before 28/11/2026, or never online since).
class NoPrekeyBundleException implements Exception {
  const NoPrekeyBundleException();

  @override
  String toString() => 'NoPrekeyBundleException: the contact has no published prekeys yet';
}
