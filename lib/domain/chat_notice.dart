import '../l10n/l10n.dart';

/// Module 3: tin nhắn hệ thống trong một đoạn chat riêng, không phải chữ hay
/// file: thông báo "đã xác nhận khoá" và (module 6) các thông báo bạn bè.
///
/// Khi một người quét mã QR của người kia (hoặc bật "Đã xác minh" trong hồ
/// sơ), Haha gửi cho người được quét một tin nhắn NIP-17 loại riêng của Haha
/// (rumor kind 1815, xem `NostrKinds.hahaKeyConfirmation`). Tin này đi đúng
/// đường của tin nhắn chữ: mã hoá đầu cuối, đồng hồ, 1 tích, 2 tích, quá 30
/// giây thì báo lỗi và gửi lại được. Hai bên thấy một dòng giữa màn chat:
/// "Bạn đã xác nhận khoá của Minh" và "Lan đã xác nhận khoá của bạn"; người
/// nhận còn có thông báo của Android.
///
/// Lưu trong Isar theo số thứ tự (StoredMessage.notice): chỉ thêm giá trị mới
/// ở cuối. Tin nhắn cũ của module 1 và 2 không có trường này nên đọc ra 0,
/// tức là [ChatNotice.none].
enum ChatNotice {
  /// Tin nhắn thường (chữ hoặc file).
  none,

  /// Thông báo đã xác nhận khoá công khai của người nhận.
  keyConfirmed,

  // --- Module 6: bạn bè (rumor kind 1816 đến 1819) ---

  /// Lời mời kết bạn (kind 1816).
  friendRequest,

  /// Đồng ý kết bạn (kind 1817): từ đây hai người gửi file cho nhau được.
  friendAccepted,

  /// Từ chối lời mời kết bạn (kind 1819).
  friendDeclined,

  /// Huỷ kết bạn khi đã là bạn bè (kind 1818).
  friendRemoved,

  /// Rút lại lời mời chưa được trả lời (cũng là kind 1818).
  friendRequestCancelled,
}

/// Module 6: thông báo này là một thông báo bạn bè.
bool isFriendNotice(ChatNotice notice) =>
    notice == ChatNotice.friendRequest ||
    notice == ChatNotice.friendAccepted ||
    notice == ChatNotice.friendDeclined ||
    notice == ChatNotice.friendRemoved ||
    notice == ChatNotice.friendRequestCancelled;

/// Văn bản xem trước trong danh sách chat và trong thông báo của Android.
/// Tên người kia đã nằm ở tiêu đề hàng chat (và tiêu đề thông báo), nên câu
/// này không lặp lại tên.
String chatNoticePreview(ChatNotice notice, {required bool fromMe}) {
  switch (notice) {
    case ChatNotice.keyConfirmed:
      return fromMe ? l10n.youConfirmedTheKey : l10n.confirmedYourKey;
    case ChatNotice.friendRequest:
      return fromMe ? l10n.youSentAFriendRequest : l10n.wantsToBeYourFriend;
    case ChatNotice.friendAccepted:
      return fromMe ? l10n.youAcceptedTheFriendRequest : l10n.acceptedTheFriendRequest;
    case ChatNotice.friendDeclined:
      return fromMe ? l10n.youDeclinedTheFriendRequest : l10n.declinedTheFriendRequest;
    case ChatNotice.friendRemoved:
      return fromMe ? l10n.youRemovedThisFriend : l10n.removedYouAsAFriend;
    case ChatNotice.friendRequestCancelled:
      return fromMe ? l10n.youWithdrewTheFriendRequest : l10n.withdrewTheFriendRequest;
    case ChatNotice.none:
      return '';
  }
}

/// Câu hiện ở giữa màn chat với [peerName] (tên người kia).
String chatNoticeLine(ChatNotice notice, {required bool fromMe, required String peerName}) {
  switch (notice) {
    case ChatNotice.keyConfirmed:
      return fromMe ? l10n.youConfirmedSKey(peerName) : l10n.confirmedYourKey2(peerName);
    case ChatNotice.friendRequest:
      return fromMe ? l10n.youSentAFriendRequestTo(peerName) : l10n.wantsToBeYourFriend2(peerName);
    case ChatNotice.friendAccepted:
      return fromMe
          ? l10n.youAndAreNowFriendsAnd(peerName)
          : l10n.acceptedYourFriendRequestYouCan(peerName);
    case ChatNotice.friendDeclined:
      return fromMe
          ? l10n.youDeclinedSFriendRequest(peerName)
          : l10n.declinedTheFriendRequest2(peerName);
    case ChatNotice.friendRemoved:
      return fromMe ? l10n.youRemovedAsAFriend(peerName) : l10n.removedYouAsAFriend2(peerName);
    case ChatNotice.friendRequestCancelled:
      return fromMe ? l10n.youWithdrewTheFriendRequest : l10n.withdrewTheFriendRequest2(peerName);
    case ChatNotice.none:
      return '';
  }
}
