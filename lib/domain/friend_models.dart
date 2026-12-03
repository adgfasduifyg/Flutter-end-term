/// Module 6 "bạn bè": ai được gửi file cho mình.
///
/// Mọi người vẫn nhắn tin chữ được với bất kỳ ai, nhưng chỉ BẠN BÈ mới gửi
/// file cho nhau được, và chỉ khi CẢ HAI cùng xác nhận: một người gửi lời
/// mời kết bạn, người kia bấm "Đồng ý". Lời mời, đồng ý, từ chối và huỷ kết
/// bạn là tin nhắn NIP-17 riêng của Haha (rumor kind 1816 đến 1819, xem
/// `NostrKinds`), đi đúng đường của tin nhắn chữ (mã hoá đầu cuối, tích,
/// gửi lại) và hiện thành một dòng giữa màn chat.
///
/// Lưu trên `Contact.friendState` theo số thứ tự: chỉ thêm giá trị ở cuối.
library;

/// Quan hệ bạn bè với một người, nhìn từ máy này.
enum FriendState {
  /// Chưa là bạn bè (mặc định, kể cả liên hệ cũ trước module 6).
  none,

  /// Mình đã gửi lời mời, chờ người kia đồng ý.
  requestSent,

  /// Người kia đã gửi lời mời, chờ mình đồng ý hoặc từ chối.
  requestReceived,

  /// Hai bên đã cùng xác nhận: gửi file cho nhau được.
  friends,
}

/// Trạng thái bạn bè đã lưu của một người.
class FriendRecord {
  const FriendRecord(this.state, {this.peerSignalAt = 0});

  static const FriendRecord none = FriendRecord(FriendState.none);

  final FriendState state;

  /// Giờ tạo (giây unix, theo đồng hồ của người kia) của tin bạn bè mới nhất
  /// đã xử lý từ người đó. Tin cũ hơn đến muộn (relay gửi lệch thứ tự) bị bỏ
  /// qua, để "huỷ kết bạn" không bị một lời mời cũ đè lên.
  final int peerSignalAt;
}
