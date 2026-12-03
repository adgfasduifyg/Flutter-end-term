part of 'messaging_engine.dart';

/// Module 6: friend requests, accepts, declines and removals (rumor kinds
/// 1816-1819).
extension _Friends on MessagingEngine {
  // --- Module 6: bạn bè ---

  /// Gửi lời mời kết bạn cho [peerPubkey] (lưu dòng "Bạn đã gửi lời mời kết
  /// bạn", gửi như tin nhắn chữ). Khi người kia đã mời mình trước thì đây
  /// là đồng ý luôn ([acceptFriendRequest]). Trả về id của thông báo, hoặc
  /// null khi không cần gửi gì (đã là bạn bè, hoặc lời mời trước còn chờ).
  Future<String?> _sendFriendRequest(String peerPubkey) async {
    final peer = _checkPeer(peerPubkey);
    switch ((await _store.friendOf(peer)).state) {
      case FriendState.friends:
      case FriendState.requestSent:
        return null;
      case FriendState.requestReceived:
        return acceptFriendRequest(peer);
      case FriendState.none:
        await _store.setFriendState(peer, FriendState.requestSent);
        return _saveAndDeliver(
          peer,
          NostrKinds.hahaFriendRequest,
          '',
          notice: ChatNotice.friendRequest,
        );
    }
  }

  /// Đồng ý lời mời kết bạn của [peerPubkey]: từ đây hai người gửi file cho
  /// nhau được. Null khi không có lời mời nào đang chờ.
  Future<String?> _acceptFriendRequest(String peerPubkey) async {
    final peer = _checkPeer(peerPubkey);
    if ((await _store.friendOf(peer)).state != FriendState.requestReceived) return null;
    await _store.setFriendState(peer, FriendState.friends);
    return _saveAndDeliver(
      peer,
      NostrKinds.hahaFriendAccept,
      '',
      notice: ChatNotice.friendAccepted,
    );
  }

  /// Từ chối lời mời kết bạn của [peerPubkey]. Null khi không có lời mời nào.
  Future<String?> _declineFriendRequest(String peerPubkey) async {
    final peer = _checkPeer(peerPubkey);
    if ((await _store.friendOf(peer)).state != FriendState.requestReceived) return null;
    await _store.setFriendState(peer, FriendState.none);
    return _saveAndDeliver(
      peer,
      NostrKinds.hahaFriendDecline,
      '',
      notice: ChatNotice.friendDeclined,
    );
  }

  /// Huỷ kết bạn với [peerPubkey], hoặc rút lại lời mời chưa được trả lời.
  /// [keepNotice] false (khi xoá đoạn chat): không lưu dòng thông báo nào,
  /// chỉ thử gửi một lần. Null khi không có gì để huỷ.
  Future<String?> _removeFriend(String peerPubkey, {bool keepNotice = true}) async {
    final peer = _checkPeer(peerPubkey);
    final current = (await _store.friendOf(peer)).state;
    if (current != FriendState.friends && current != FriendState.requestSent) return null;
    await _store.setFriendState(peer, FriendState.none);
    if (!keepNotice) {
      final rumor = NostrEvent.rumor(
        pubkey: _keys.publicKeyHex,
        kind: NostrKinds.hahaFriendRemove,
        tags: <List<String>>[
          <String>['p', peer],
        ],
        content: '',
        createdAt: _nowSeconds(),
      );
      try {
        await sendRumor(peer, rumor);
      } catch (_) {
        // Best effort: the chat is being deleted.
      }
      return null;
    }
    return _saveAndDeliver(
      peer,
      NostrKinds.hahaFriendRemove,
      '',
      notice: current == FriendState.friends
          ? ChatNotice.friendRemoved
          : ChatNotice.friendRequestCancelled,
    );
  }

  String _checkPeer(String peerPubkey) {
    final peer = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(peer)) throw ArgumentError(l10n.invalidPublicKey);
    if (peer == _keys.publicKeyHex) throw ArgumentError(l10n.thisIsYourOwnKey2);
    return peer;
  }

  /// Module 6: một tin bạn bè của [sender]. Chỉ nhận khi thẻ p duy nhất là
  /// khoá của mình. Tin cũ hơn tin bạn bè mới nhất đã xử lý của người đó bị
  /// bỏ qua (relay gửi lệch thứ tự). Tin không hợp lệ ở trạng thái hiện tại
  /// (ví dụ "đồng ý" khi mình chưa mời) không đổi gì và không hiện gì: không
  /// ai tự biến mình thành bạn bè của người khác được.
  Future<void> _onFriendMessage(
    NostrEvent rumor,
    String sender,
    int wrapCreatedAt,
    int generation,
  ) async {
    final others = _otherMembers(rumor, sender);
    if (others.length != 1 || others.first != _keys.publicKeyHex) return;
    final record = await _store.friendOf(sender);
    final seenAt = max(record.peerSignalAt, _friendSignalAt[sender] ?? 0);
    if (rumor.createdAt < seenAt) return;
    final step = MessagingEngine.friendTransition(rumor.kind, record.state);
    if (step == null) {
      // Chỉ ghi nhận giờ (không tạo đoạn chat cho người lạ).
      _friendSignalAt[sender] = max(seenAt, rumor.createdAt);
      return;
    }
    final saved = await _onChatMessage(
      rumor,
      sender,
      wrapCreatedAt,
      generation,
      notice: step.notice,
    );
    if (!saved || !_isCurrent(generation)) return;
    _friendSignalAt[sender] = max(seenAt, rumor.createdAt);
    await _store.setFriendState(sender, step.next, peerSignalAt: rumor.createdAt);
    if (step.reply && _isCurrent(generation)) {
      // Hai người cùng mời nhau (hoặc người kia mất trạng thái): đồng ý luôn.
      await _saveAndDeliver(
        sender,
        NostrKinds.hahaFriendAccept,
        '',
        notice: ChatNotice.friendAccepted,
      );
    }
  }
}

/// Module 6: what an incoming friend message does ([MessagingEngine.friendTransition]).
class FriendTransition {
  const FriendTransition(this.next, this.notice, {this.reply = false});

  final FriendState next;

  /// The line shown in the chat.
  final ChatNotice notice;

  /// Answer with an accept at once.
  final bool reply;
}
