part of 'messaging_engine.dart';

/// Inbox relay lists (kind 10050): the peers' (looked up, cached 24 h)
/// and ours (published until a relay accepted it).
extension _RelayLists on MessagingEngine {
  /// The peer's inbox relays: from the 24 h cache, else looked up (at most
  /// about 4 s). Empty when the peer published none.
  Future<List<String>> _peerInboxRelays(String peer, int generation) async {
    try {
      final (cached, fetchedAt) = await _store.inboxRelays(peer);
      final fresh =
          fetchedAt != null && _clock().difference(fetchedAt) < MessagingEngine.inboxRelayCacheAge;
      if (fresh) return cached;
      final running = _lookups[peer];
      if (running != null) return await running;
      final lookup = _lookupInboxRelays(peer, cached, generation).timeout(
        MessagingEngine.inboxLookupTimeout + const Duration(milliseconds: 500),
        onTimeout: () => cached,
      );
      _lookups[peer] = lookup;
      try {
        return await lookup;
      } finally {
        if (identical(_lookups[peer], lookup)) _lookups.remove(peer);
      }
    } catch (_) {
      return const <String>[];
    }
  }

  Future<List<String>> _lookupInboxRelays(
    String peer,
    List<String> fallback,
    int generation,
  ) async {
    final pool = _pool;
    if (pool == null || !_isCurrent(generation)) return fallback;
    final result = await pool.query(<Map<String, dynamic>>[
      <String, dynamic>{
        'kinds': <int>[NostrKinds.dmRelayList],
        'authors': <String>[peer],
        'limit': 1,
      },
    ], timeout: MessagingEngine.inboxLookupTimeout);
    NostrEvent? newest;
    for (final event in result.events) {
      if (event.kind != NostrKinds.dmRelayList || event.pubkey != peer) continue;
      if (newest == null || event.createdAt > newest.createdAt) newest = event;
    }
    // Nobody answered: keep the old list and ask again next time.
    if (newest == null && result.relaysAnswered == 0) return fallback;
    final relays = newest == null ? <String>[] : _relayListOf(newest);
    if (_isCurrent(generation)) await _store.setInboxRelays(peer, relays);
    return relays;
  }

  /// Publishes our kind 10050 (the inbox relays) until one relay accepted it
  /// once.
  Future<void> _publishRelayListIfNeeded(int generation, {bool force = false}) async {
    if (!_isCurrent(generation)) return;
    if (_relayListGeneration == generation) {
      // Module 8: the list changed while the old one was being published.
      if (force) _relayListAgain = true;
      return;
    }
    _relayListGeneration = generation;
    try {
      if (await _store.inboxRelayListPublished()) return;
      final pool = _pool;
      if (pool == null || !_isCurrent(generation)) return;
      final list = _inboxRelays;
      // A newer list must not have the same time as the one it replaces.
      final createdAt = max(_nowSeconds(), _relayListAt + 1);
      _relayListAt = createdAt;
      final event = NostrEvent.signed(
        keys: _keys,
        kind: NostrKinds.dmRelayList,
        tags: <List<String>>[
          for (final url in list) <String>['relay', url],
        ],
        content: '',
        createdAt: createdAt,
      );
      final accepted = await pool.publish(event, timeout: _sendTimeout);
      // Module 8: only when the list did not change meanwhile.
      if (accepted && _isCurrent(generation) && identical(list, _inboxRelays)) {
        await _store.setInboxRelayListPublished(true);
      }
    } catch (_) {
      // Tried again on the next reconnect or start.
    } finally {
      if (_relayListGeneration == generation) _relayListGeneration = null;
      if (_relayListAgain && _isCurrent(generation)) {
        _relayListAgain = false;
        unawaited(_publishRelayListIfNeeded(generation));
      }
    }
  }
}

List<String> _relayListOf(NostrEvent event) {
  final relays = <String>[];
  for (final raw in event.tagValues('relay')) {
    final url = RelayPool.normalizeRelayUrl(raw);
    if (url == null || relays.contains(url)) continue;
    relays.add(url);
    if (relays.length == MessagingEngine.maxPeerInboxRelays) break;
  }
  return relays;
}
