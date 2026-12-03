// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get hahaCouldNotStart => 'Không khởi động được Haha';

  @override
  String get allDataWasDeletedANew =>
      'Đã xoá toàn bộ dữ liệu. Haha đã trở về như mới cài đặt.';

  @override
  String get wipeNotCompleteSomeDataMay =>
      'Xoá chưa hoàn tất, một số dữ liệu có thể còn. Chạm logo 3 lần để thử lại.';

  @override
  String get deleteAllData => 'Xoá toàn bộ dữ liệu?';

  @override
  String get yourIdentityKeysMessagesAndFiles =>
      'Danh tính, khoá, tin nhắn, file và mọi cài đặt (ngôn ngữ, màu giao diện, biểu tượng, khoá ứng dụng) trên điện thoại này sẽ bị xoá. Haha trở về như mới cài đặt. Không thể hoàn tác.';

  @override
  String get cancel => 'Huỷ';

  @override
  String get delete => 'Xoá';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String get today => 'Hôm nay';

  @override
  String text(Object day, Object month) {
    return '$day tháng $month';
  }

  @override
  String leaveGroup(Object name) {
    return 'Rời nhóm \"$name\"?';
  }

  @override
  String get membersWillSeeThatYouLeft =>
      'Các thành viên sẽ thấy bạn đã rời nhóm. Tin nhắn của nhóm trên máy này sẽ bị xoá. Muốn vào lại, bạn cần khoá nhóm mới và được chủ nhóm duyệt.';

  @override
  String get leaveGroup2 => 'Rời nhóm';

  @override
  String deleteChannel(Object name) {
    return 'Xoá kênh \"$name\"?';
  }

  @override
  String get theChannelSPostingKeyIs =>
      'Khoá đăng bài của kênh chỉ có trên máy này: sau khi xoá, không ai đăng bài lên kênh được nữa. Các bài đã đăng vẫn công khai trên relay.';

  @override
  String get deleteChannel2 => 'Xoá kênh';

  @override
  String unfollowChannel(Object name) {
    return 'Bỏ theo dõi kênh \"$name\"?';
  }

  @override
  String get theChannelSPostsWillBe =>
      'Bài đăng của kênh sẽ bị xoá khỏi máy này. Bạn có thể theo dõi lại bằng mã kênh.';

  @override
  String get unfollow => 'Bỏ theo dõi';

  @override
  String get couldNotDecryptThisMessage => '[Không giải mã được tin nhắn]';

  @override
  String get invalidPublicKey => 'Khoá công khai không hợp lệ';

  @override
  String get you => 'Bạn';

  @override
  String get originalIcon => 'Biểu tượng gốc';

  @override
  String get looksLikeANotesApp => 'Trông như ứng dụng ghi chú';

  @override
  String get looksLikeAWeatherApp => 'Trông như ứng dụng thời tiết';

  @override
  String get looksLikeACalendarApp => 'Trông như ứng dụng lịch';

  @override
  String get looksLikeAVoiceRecorderApp => 'Trông như ứng dụng ghi âm';

  @override
  String get youConfirmedTheKey => 'Bạn đã xác nhận khoá';

  @override
  String get confirmedYourKey => 'Đã xác nhận khoá của bạn';

  @override
  String get youSentAFriendRequest => 'Bạn đã gửi lời mời kết bạn';

  @override
  String get wantsToBeYourFriend => 'Muốn kết bạn với bạn';

  @override
  String get youAcceptedTheFriendRequest => 'Bạn đã đồng ý kết bạn';

  @override
  String get acceptedTheFriendRequest => 'Đã đồng ý kết bạn';

  @override
  String get youDeclinedTheFriendRequest => 'Bạn đã từ chối lời mời kết bạn';

  @override
  String get declinedTheFriendRequest => 'Đã từ chối lời mời kết bạn';

  @override
  String get youRemovedThisFriend => 'Bạn đã huỷ kết bạn';

  @override
  String get removedYouAsAFriend => 'Đã huỷ kết bạn';

  @override
  String get youWithdrewTheFriendRequest => 'Bạn đã rút lại lời mời kết bạn';

  @override
  String get withdrewTheFriendRequest => 'Đã rút lại lời mời kết bạn';

  @override
  String youConfirmedSKey(Object peerName) {
    return 'Bạn đã xác nhận khoá của $peerName';
  }

  @override
  String confirmedYourKey2(Object peerName) {
    return '$peerName đã xác nhận khoá của bạn';
  }

  @override
  String youSentAFriendRequestTo(Object peerName) {
    return 'Bạn đã gửi lời mời kết bạn tới $peerName';
  }

  @override
  String wantsToBeYourFriend2(Object peerName) {
    return '$peerName muốn kết bạn với bạn';
  }

  @override
  String youAndAreNowFriendsAnd(Object peerName) {
    return 'Bạn và $peerName đã là bạn bè, gửi file cho nhau được';
  }

  @override
  String acceptedYourFriendRequestYouCan(Object peerName) {
    return '$peerName đã đồng ý kết bạn, hai bạn gửi file cho nhau được';
  }

  @override
  String youDeclinedSFriendRequest(Object peerName) {
    return 'Bạn đã từ chối lời mời kết bạn của $peerName';
  }

  @override
  String declinedTheFriendRequest2(Object peerName) {
    return '$peerName đã từ chối lời mời kết bạn';
  }

  @override
  String youRemovedAsAFriend(Object peerName) {
    return 'Bạn đã huỷ kết bạn với $peerName';
  }

  @override
  String removedYouAsAFriend2(Object peerName) {
    return '$peerName đã huỷ kết bạn';
  }

  @override
  String withdrewTheFriendRequest2(Object peerName) {
    return '$peerName đã rút lại lời mời kết bạn';
  }

  @override
  String get fileTooLarge => 'File quá lớn so với bộ nhớ còn trống.';

  @override
  String get invalidFileInformation => 'Thông tin file không hợp lệ';

  @override
  String get couldNotConnectToThisRelay =>
      'Không kết nối được tới relay này (sai địa chỉ, relay đang tắt hoặc mạng chặn). Haha chỉ thêm relay đã kết nối thử thành công.';

  @override
  String get thisPhoneCannotChangeTheIcon =>
      'Máy này không đổi được biểu tượng.';

  @override
  String get publicKeyCopied => 'Đã sao chép khoá công khai';

  @override
  String get account => 'Tài khoản';

  @override
  String get anonymousNoSignUp => 'Ẩn danh · không cần đăng ký';

  @override
  String get nickname => 'BIỆT DANH';

  @override
  String get changeNickname => 'Đổi biệt danh';

  @override
  String get yourNicknameIsShownToOthers =>
      'Biệt danh hiển thị với người khác. Bạn có thể đổi bất cứ lúc nào.';

  @override
  String get publicKey => 'KHOÁ CÔNG KHAI';

  @override
  String publicKey2(Object npub) {
    return 'Khoá công khai $npub';
  }

  @override
  String get copyPublicKey => 'Sao chép khoá công khai';

  @override
  String get thisKeyIsYourIdentityNo =>
      'Khoá này là danh tính của bạn, không cần tài khoản. Gửi nó cho bạn bè để họ nhắn tin cho bạn.';

  @override
  String get myQrCode => 'Mã QR của tôi';

  @override
  String get scanQrCode => 'Quét mã QR';

  @override
  String get back => 'Quay lại';

  @override
  String get comingSoon => 'Sắp có';

  @override
  String leaveEmptyToUseTheDefault(Object defaultName) {
    return 'Để trống để dùng tên mặc định $defaultName.';
  }

  @override
  String get save => 'Lưu';

  @override
  String get couldNotLoadTheChatList => 'Không tải được danh sách đoạn chat.';

  @override
  String get noChatsFound => 'Không tìm thấy đoạn chat nào.';

  @override
  String get chats => 'Đoạn chat';

  @override
  String get connecting => 'Đang kết nối…';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get clearSearch => 'Xoá tìm kiếm';

  @override
  String get newText => 'Tạo mới';

  @override
  String get noChatsYet => 'Chưa có đoạn chat nào';

  @override
  String get pasteThePublicKeyNpubOf =>
      'Dán khoá công khai (npub) của người bạn muốn nhắn để bắt đầu một đoạn chat riêng tư.';

  @override
  String get startANewChat => 'Bắt đầu đoạn chat mới';

  @override
  String get close => 'Đóng';

  @override
  String get newMessage => 'Tin nhắn mới';

  @override
  String get pasteTheOtherPersonSPublic =>
      'Dán khoá công khai (npub) của người kia';

  @override
  String get newGroup => 'Nhóm mới';

  @override
  String get nameTheGroupAndAddMembers => 'Đặt tên nhóm và thêm thành viên';

  @override
  String get joinWithAGroupKey => 'Tham gia bằng khoá nhóm';

  @override
  String get enterTheKeyOrScanThe => 'Nhập khoá hoặc quét mã QR khoá nhóm';

  @override
  String get newChannel => 'Kênh mới';

  @override
  String get createYourOwnChannel => 'Tạo kênh của bạn';

  @override
  String get followAChannel => 'Theo dõi kênh';

  @override
  String get scanAChannelQrCodeTo => 'Quét mã QR kênh để luôn nhận tin mới';

  @override
  String get pasteThePublicKeyOfThe =>
      'Hãy dán khoá công khai của người bạn muốn nhắn.';

  @override
  String get invalidPublicKeyCheckTheNpub =>
      'Khoá công khai không hợp lệ. Hãy kiểm tra lại npub bạn được gửi.';

  @override
  String get thisIsYourOwnPublicKey => 'Đây là khoá công khai của chính bạn.';

  @override
  String get theClipboardIsEmpty => 'Bộ nhớ tạm đang trống.';

  @override
  String get couldNotCreateTheChatPlease =>
      'Không tạo được đoạn chat. Vui lòng thử lại.';

  @override
  String get startChatting => 'Bắt đầu trò chuyện';

  @override
  String get publicKey3 => 'Khoá công khai';

  @override
  String get pasteThePublicKeyNpubThe =>
      'Dán khoá công khai (npub) mà người kia gửi cho bạn. Cũng nhận nprofile, liên kết nostr: hoặc khoá hex.';

  @override
  String get pasteFromClipboard => 'Dán từ bộ nhớ tạm';

  @override
  String get nicknameOptional => 'Tên gợi nhớ (tuỳ chọn)';

  @override
  String get onlySavedOnThisPhoneThe =>
      'Chỉ lưu trên điện thoại này, người kia không thấy.';

  @override
  String get paste => 'Dán';

  @override
  String get exampleMinh => 'Ví dụ: Minh';

  @override
  String block(Object displayName) {
    return 'Chặn $displayName?';
  }

  @override
  String unblock(Object displayName) {
    return 'Bỏ chặn $displayName?';
  }

  @override
  String get hahaWillIgnoreEveryMessageFile =>
      'Haha sẽ bỏ qua mọi tin nhắn, file và lời mời của người này, kể cả khi bạn xoá đoạn chat. Họ không được báo.';

  @override
  String get youWillGetMessagesFilesAnd =>
      'Bạn sẽ nhận lại tin nhắn, file và lời mời của người này.';

  @override
  String get block2 => 'Chặn';

  @override
  String get unblock2 => 'Bỏ chặn';

  @override
  String get deleteChat => 'Xoá đoạn chat?';

  @override
  String allMessagesWithWillBeDeleted(Object displayName) {
    return 'Toàn bộ tin nhắn với $displayName sẽ bị xoá khỏi điện thoại này. Không thể hoàn tác.';
  }

  @override
  String get thatDidNotWorkPleaseTry =>
      'Không thực hiện được. Vui lòng thử lại.';

  @override
  String get deleteChannelFromPhone => 'Xoá kênh khỏi máy';

  @override
  String get unfollowChannel2 => 'Bỏ theo dõi kênh';

  @override
  String get deleteChat2 => 'Xoá đoạn chat';

  @override
  String get removeFromFavorites => 'Bỏ khỏi yêu thích';

  @override
  String get addToFavorites => 'Thêm vào yêu thích';

  @override
  String get blocked => 'Đã chặn';

  @override
  String get noMessagesYet => 'Chưa có tin nhắn';

  @override
  String unreadMessages(int count) {
    return '$count tin nhắn chưa đọc';
  }

  @override
  String comingSoon2(Object title) {
    return '$title, sắp có';
  }

  @override
  String get sending => 'Đang gửi';

  @override
  String get sent => 'Đã gửi';

  @override
  String get sendingFailed => 'Gửi không thành công';

  @override
  String get favorite => 'Yêu thích';

  @override
  String block3(Object name) {
    return 'Chặn $name?';
  }

  @override
  String unblock3(Object name) {
    return 'Bỏ chặn $name?';
  }

  @override
  String get youWillNoLongerGetMessages =>
      'Bạn sẽ không nhận tin nhắn từ người này nữa. Người này không được thông báo.';

  @override
  String get youWillGetMessagesFromThis =>
      'Bạn sẽ nhận lại tin nhắn từ người này.';

  @override
  String removeAsAFriend(Object name) {
    return 'Huỷ kết bạn với $name?';
  }

  @override
  String youWillNoLongerBeAble(Object name) {
    return 'Hai bạn sẽ không gửi file cho nhau được nữa (vẫn nhắn tin được). $name sẽ được báo.';
  }

  @override
  String get removeFriend => 'Huỷ kết bạn';

  @override
  String allMessagesWithWillBeDeleted2(Object displayName, Object b) {
    return 'Toàn bộ tin nhắn với $displayName sẽ bị xoá khỏi điện thoại này. ${b}Không thể hoàn tác.';
  }

  @override
  String get couldNotDeleteTheChatPlease =>
      'Không xoá được đoạn chat. Vui lòng thử lại.';

  @override
  String get addFriend => 'Kết bạn';

  @override
  String onlyFriendsCanSendEachOther(Object name) {
    return 'Chỉ bạn bè mới gửi file cho nhau được. $name cần đồng ý.';
  }

  @override
  String get friendRequestSent => 'Đã gửi lời mời kết bạn';

  @override
  String waitingForToAccept(Object name) {
    return 'Chờ $name đồng ý';
  }

  @override
  String get withdrawRequest => 'Rút lại lời mời';

  @override
  String get acceptFriendRequest => 'Đồng ý kết bạn';

  @override
  String wantsToBeFriendsToSend(Object name) {
    return '$name muốn kết bạn để gửi file cho nhau';
  }

  @override
  String get decline => 'Từ chối';

  @override
  String get friends => 'Bạn bè';

  @override
  String get youCanSendFilesStraightTo =>
      'Hai bạn gửi file thẳng cho nhau được';

  @override
  String get contactNotFound => 'Không tìm thấy người liên hệ.';

  @override
  String get safetyNumber => 'MÃ AN TOÀN';

  @override
  String get verified => 'Đã xác minh';

  @override
  String turnOnWhenThisNumberMatches(Object name) {
    return 'Bật khi mã này trùng với mã trên máy của $name. Người đó sẽ được báo.';
  }

  @override
  String get friends2 => 'BẠN BÈ';

  @override
  String get rename => 'Đổi tên';

  @override
  String unblock4(Object name) {
    return 'Bỏ chặn $name';
  }

  @override
  String block4(Object name) {
    return 'Chặn $name';
  }

  @override
  String get copied => 'Đã sao chép';

  @override
  String get notVerified => 'Chưa xác minh';

  @override
  String get thisNameIsOnlySavedOn =>
      'Tên này chỉ lưu trên điện thoại của bạn.';

  @override
  String get couldNotSendTheMessagePlease =>
      'Không gửi được tin nhắn. Vui lòng thử lại.';

  @override
  String get couldNotResendPleaseTryAgain =>
      'Không gửi lại được. Vui lòng thử lại.';

  @override
  String get messageCopied => 'Đã sao chép tin nhắn';

  @override
  String get couldNotSendTheFilePlease =>
      'Không gửi được file. Vui lòng thử lại.';

  @override
  String get couldNotSendTryAgainLater => 'Không gửi được. Thử lại sau.';

  @override
  String savedTo(Object location) {
    return 'Đã lưu vào $location';
  }

  @override
  String get couldNotSaveTheFileTry => 'Không lưu được file. Thử lại sau.';

  @override
  String get couldNotReceiveItAgainTry => 'Không nhận lại được. Thử lại sau.';

  @override
  String get sendDirectlyWhileTorIsOn => 'Gửi thẳng khi Tor đang bật?';

  @override
  String get receiveDirectlyWhileTorIsOn => 'Nhận thẳng khi Tor đang bật?';

  @override
  String get messagesStillGoThroughTorBut =>
      'Tin nhắn vẫn đi qua Tor, nhưng file đi thẳng giữa hai máy nên máy bên kia sẽ thấy địa chỉ IP của bạn. Nội dung file vẫn được mã hoá đầu cuối.';

  @override
  String get sendDirectlyAnyway => 'Vẫn gửi thẳng';

  @override
  String get receiveDirectlyAnyway => 'Vẫn nhận thẳng';

  @override
  String get couldNotConnectDirectlyTryAgain =>
      'Không nối thẳng được. Thử lại sau.';

  @override
  String get couldNotCancelPleaseTryAgain =>
      'Không huỷ được. Vui lòng thử lại.';

  @override
  String get resend => 'Gửi lại';

  @override
  String get copy => 'Sao chép';

  @override
  String get cancelSending => 'Huỷ gửi';

  @override
  String get couldNotUnblockPleaseTryAgain =>
      'Không bỏ chặn được. Vui lòng thử lại.';

  @override
  String get privateMessagesAreEndToEnd =>
      'Tin nhắn riêng được mã hoá đầu cuối';

  @override
  String sProfile(Object name) {
    return 'Hồ sơ của $name';
  }

  @override
  String get contactInfo => 'Thông tin người liên hệ';

  @override
  String privateGroupMembers(int membersLength) {
    return 'Nhóm riêng tư · $membersLength thành viên';
  }

  @override
  String get publicChannelYouAreTheOwner => 'Kênh công khai · bạn là chủ kênh';

  @override
  String get publicChannel => 'Kênh công khai';

  @override
  String get groupKey => 'Khoá nhóm';

  @override
  String get channelQrCode => 'Mã QR kênh';

  @override
  String get qrCodeAndKeyToInvite => 'Mã QR và khoá để mời người khác';

  @override
  String get soOthersCanFollowTheChannel => 'Để người khác theo dõi kênh';

  @override
  String get addMembers => 'Thêm thành viên';

  @override
  String members(Object membersLength) {
    return 'Thành viên · $membersLength';
  }

  @override
  String get groupCreator => 'Người tạo nhóm';

  @override
  String get couldNotSendPleaseTryAgain => 'Không gửi được. Vui lòng thử lại.';

  @override
  String get couldNotLeaveTheGroupPlease =>
      'Không rời nhóm được. Vui lòng thử lại.';

  @override
  String get message => 'Nhắn tin...';

  @override
  String get postToTheChannel => 'Đăng bài lên kênh...';

  @override
  String get notSentTapToResend => 'Chưa gửi được · Chạm để gửi lại';

  @override
  String groupMembers(int membersLength) {
    return 'Nhóm · $membersLength thành viên';
  }

  @override
  String get publicChannelOnlyYouPost => 'Kênh công khai · chỉ bạn đăng bài';

  @override
  String get groupInfo => 'Thông tin nhóm';

  @override
  String get channelInfo => 'Thông tin kênh';

  @override
  String members2(int membersLength) {
    return '$membersLength thành viên';
  }

  @override
  String get thisGroupOrChannelIsNo => 'Nhóm hoặc kênh này không còn trên máy.';

  @override
  String get sendFile => 'Gửi file';

  @override
  String get send => 'Gửi';

  @override
  String get youBlockedThisPerson => 'Bạn đã chặn người này';

  @override
  String file(Object fileName, Object size, Object status) {
    return 'File $fileName, $size$status';
  }

  @override
  String get saveFileToPhone => 'Lưu file về máy';

  @override
  String get receiveAgain => 'Nhận lại';

  @override
  String pictureTapToViewFullScreen(Object fileName) {
    return 'Ảnh $fileName. Chạm để xem toàn màn hình';
  }

  @override
  String get cannotShowThisPicture => 'Không hiện được ảnh này.';

  @override
  String encrypting(Object f) {
    return 'Đang mã hoá $f';
  }

  @override
  String get encrypting2 => 'Đang mã hoá';

  @override
  String get connectingDirectly => 'Đang nối thẳng';

  @override
  String sendingDirectly(Object f) {
    return 'Đang gửi thẳng $f';
  }

  @override
  String receiving(Object f) {
    return 'Đang nhận $f';
  }

  @override
  String get checking => 'Đang kiểm tra';

  @override
  String saving(Object f) {
    return 'Đang lưu $f';
  }

  @override
  String get torIsOnSendingDirectlyLets =>
      'Tor đang bật: gửi thẳng sẽ cho máy người nhận thấy địa chỉ IP của bạn';

  @override
  String get torIsOnReceivingDirectlyLets =>
      'Tor đang bật: nhận thẳng sẽ cho máy người gửi thấy địa chỉ IP của bạn';

  @override
  String get noDirectConnectionYetHahaWill =>
      'Chưa nối thẳng được, Haha sẽ thử lại';

  @override
  String get interruptedHahaWillContinueSending =>
      'Bị ngắt giữa chừng, Haha sẽ gửi tiếp';

  @override
  String get waitingToSend => 'Đang chờ gửi';

  @override
  String get notSentYet => 'Chưa gửi được';

  @override
  String get waitingForTheReceiverToOpen => 'Chờ người nhận mở Haha';

  @override
  String get deliveredToTheReceiverSPhone => 'Đã gửi tới máy người nhận';

  @override
  String get waitingForTheSenderSPhone => 'Chờ máy người gửi mở Haha';

  @override
  String get receivingFailed => 'Nhận không thành công';

  @override
  String get filesAreOnlyReceivedFromFriends => 'Chỉ nhận file từ bạn bè';

  @override
  String get theFileHasExpired => 'File đã hết hạn';

  @override
  String get theFileIsDamagedOrWas => 'File bị lỗi hoặc đã bị thay đổi';

  @override
  String get hahaCannotOpenThisFile => 'Haha không mở được file này';

  @override
  String expiresAt(Object when) {
    return 'Hết hạn lúc $when';
  }

  @override
  String expiredAt(Object when) {
    return 'Đã hết hạn lúc $when';
  }

  @override
  String get theFileIsRenamedToThe =>
      'Tên file được đổi theo giờ chọn. File được mã hoá trên máy rồi đi thẳng sang máy người nhận khi hai bạn cùng mở Haha (kể cả chạy nền), không qua máy chủ nào. Máy giữ file chờ gửi tối đa 72 giờ.';

  @override
  String get fileTooLarge2 => 'File quá lớn';

  @override
  String get thisFileIsTooLargeTo => 'File quá lớn so với bộ nhớ còn trống.';

  @override
  String wantsToBeFriendsToSend2(Object peerName) {
    return '$peerName muốn kết bạn để gửi file cho nhau';
  }

  @override
  String get accept => 'Đồng ý';

  @override
  String onlyFriendsCanSendEachOther2(Object peerName, Object peerName2) {
    return 'Chỉ bạn bè mới gửi file cho nhau được. Gửi lời mời kết bạn tới $peerName? Khi $peerName2 đồng ý, hai bạn gửi file thẳng cho nhau được.';
  }

  @override
  String get sendFriendRequest => 'Gửi lời mời kết bạn';

  @override
  String sentYouAFriendRequestAccept(Object peerName) {
    return '$peerName đã mời bạn kết bạn. Đồng ý để hai bạn gửi file thẳng cho nhau.';
  }

  @override
  String youSentAFriendRequestWhen(Object peerName) {
    return 'Bạn đã gửi lời mời kết bạn. Khi $peerName đồng ý, hai bạn gửi file cho nhau được.';
  }

  @override
  String get filesGoToFriendsOnly => 'Chỉ gửi file cho bạn bè';

  @override
  String get tapToResend => 'Chạm để gửi lại';

  @override
  String get openSettingsAppsHaha => 'Mở Cài đặt > Ứng dụng > Haha.';

  @override
  String get chooseBatteryOrBatterySaver => 'Chọn Pin (hoặc Tiết kiệm pin).';

  @override
  String get chooseUnrestricted => 'Chọn Không hạn chế.';

  @override
  String get turnOnAutoStartIfYour => 'Bật Tự khởi chạy nếu máy có mục này.';

  @override
  String get guide => 'Hướng dẫn';

  @override
  String get turnOffBatteryOptimization => 'Tắt tối ưu hoá pin';

  @override
  String get somePhonesXiaomiOppoSamsungStill =>
      'Một số máy (Xiaomi, OPPO, Samsung…) vẫn tắt Haha khi chạy nền. Làm theo các bước sau:';

  @override
  String get openBatterySettings => 'Mở cài đặt pin';

  @override
  String get done => 'Đã xong';

  @override
  String get permissionCheck => 'Kiểm tra quyền';

  @override
  String get hahaSPermissions => 'Quyền của Haha';

  @override
  String get turnHahaSPermissionsBackOn => 'Bật lại quyền cho Haha';

  @override
  String get everyPermissionHahaNeedsIsOn =>
      'Mọi quyền Haha cần đều đang bật. Tin nhắn sẽ đến ngay cả khi bạn đóng ứng dụng.';

  @override
  String get hahaChecksItsPermissionsAtEvery =>
      'Haha kiểm tra quyền mỗi lần mở. Có quyền đã bị tắt nên tin nhắn có thể đến chậm.';

  @override
  String get internetConnection => 'Kết nối Internet';

  @override
  String get notifications => 'Thông báo';

  @override
  String get background => 'Chạy nền';

  @override
  String get turnPermissionsBackOn => 'Bật lại quyền';

  @override
  String get later => 'Để sau';

  @override
  String get couldNotFinishPleaseTryAgain =>
      'Chưa thể hoàn tất. Vui lòng thử lại.';

  @override
  String get step13 => 'Bước 1/3';

  @override
  String get wiFiAndMobileData => 'Wi‑Fi và mạng di động';

  @override
  String get hahaSendsAndReceivesMessagesThrough =>
      'Haha gửi và nhận tin nhắn qua các relay Nostr trên Internet, nên cần dùng Wi‑Fi hoặc mạng di động.';

  @override
  String get connectingToTheTorNetworkThe =>
      'Đang kết nối mạng Tor… Lần đầu có thể mất vài phút.';

  @override
  String get couldNotConnectToTheTor =>
      'Chưa kết nối được mạng Tor. Mạng bạn đang dùng có thể chặn Tor: hãy thử lại, hoặc tắt Tor để kết nối thẳng.';

  @override
  String get noInternetConnectionYetTurnOn =>
      'Chưa kết nối được Internet. Hãy bật Wi‑Fi hoặc dữ liệu di động rồi thử lại.';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get allowConnection => 'Cho phép kết nối';

  @override
  String get step23 => 'Bước 2/3';

  @override
  String get getMessageNotifications => 'Nhận thông báo tin nhắn';

  @override
  String get letHahaTellYouAboutNew =>
      'Cho phép Haha báo cho bạn khi có tin nhắn mới, kể cả khi bạn không mở ứng dụng.';

  @override
  String get notificationsAreOn => 'Đã bật thông báo.';

  @override
  String get notificationsAreNotOnYouCan =>
      'Thông báo chưa được bật. Bạn có thể thử lại, hoặc bật sau trong Cài đặt.';

  @override
  String get continueText => 'Tiếp tục';

  @override
  String get allowNotifications => 'Cho phép thông báo';

  @override
  String get step33 => 'Bước 3/3';

  @override
  String get allowRunningInTheBackground => 'Cho phép chạy nền';

  @override
  String get keepsTheRelayConnectionWhenYou =>
      'Giữ kết nối với relay khi bạn thoát ứng dụng, để tin nhắn đến đúng lúc.';

  @override
  String get seeHowToTurnOffBattery => 'Xem hướng dẫn tắt tối ưu pin';

  @override
  String get hahaMayRunInTheBackground => 'Haha đã được phép chạy nền.';

  @override
  String get hahaMayNotRunInThe =>
      'Haha chưa được phép chạy nền nên tin nhắn có thể đến chậm khi bạn thoát ứng dụng.';

  @override
  String get finish => 'Hoàn tất';

  @override
  String get privateAnonymousMessagingNoSignUp =>
      'Ứng dụng nhắn tin riêng tư, ẩn danh.\nKhông cần đăng ký, không cần số điện thoại.';

  @override
  String get fast => 'Nhanh chóng';

  @override
  String get messagesArriveInstantlyThroughTheWorldwide =>
      'Tin nhắn đến tức thì qua mạng lưới relay\nNostr khắp thế giới, không có máy chủ trung tâm.';

  @override
  String get n1Second => '< 1 giây';

  @override
  String get free => 'Miễn phí';

  @override
  String get noAdsNoFeesHahaIs =>
      'Không quảng cáo, không trả phí.\nHaha miễn phí cho tất cả mọi người.';

  @override
  String get n0 => '0đ';

  @override
  String get secure => 'Bảo mật';

  @override
  String get noPhoneNumberNoEmailOnly =>
      'Không số điện thoại, không email. Chỉ bạn\nvà người nhận đọc được tin nhắn.';

  @override
  String get switchToLightTheme => 'Chuyển sang giao diện sáng';

  @override
  String get switchToDarkTheme => 'Chuyển sang giao diện tối';

  @override
  String get startMessaging => 'Bắt đầu nhắn tin';

  @override
  String get connectThroughTheTorNetwork => 'Kết nối qua mạng Tor';

  @override
  String get onlyMessagesGoThroughTorHides =>
      'Chỉ tin nhắn đi qua Tor (ẩn IP, chậm hơn). Gửi file thẳng thì hỏi trước.';

  @override
  String messageMeOnHahaOpenHaha(Object npub) {
    return 'Nhắn tin với mình trên Haha: mở Haha, chọn Quét mã QR và quét mã này.\nKhoá công khai của mình: $npub';
  }

  @override
  String get couldNotOpenTheShareSheet =>
      'Không mở được bảng chia sẻ. Vui lòng thử lại.';

  @override
  String pictureSavedTo(Object location) {
    return 'Đã lưu ảnh vào $location';
  }

  @override
  String get notEnoughFreeSpaceToSave => 'Không đủ chỗ trống để lưu ảnh.';

  @override
  String get couldNotSaveThePicturePlease =>
      'Không lưu được ảnh. Vui lòng thử lại.';

  @override
  String get scanThisCodeToMessageYou => 'Quét mã để nhắn tin với bạn';

  @override
  String get yourQrCode => 'Mã QR của bạn';

  @override
  String get share => 'Chia sẻ';

  @override
  String get savePicture => 'Lưu ảnh';

  @override
  String get thisIsYourOwnQrCode => 'Đây là mã QR của chính bạn.';

  @override
  String get thisIsNotAHahaQr => 'Đây không phải mã QR của Haha.';

  @override
  String get myCode => 'Mã của tôi';

  @override
  String get scanCode => 'Quét mã';

  @override
  String get cannotReadThisPictureChooseAnother =>
      'Không đọc được ảnh này. Hãy chọn ảnh khác.';

  @override
  String get noQrCodeFoundInThis => 'Không tìm thấy mã QR trong ảnh này.';

  @override
  String get theQrCodeOnlyHoldsYour =>
      'Mã QR chỉ chứa khoá công khai của bạn, không có tin nhắn hay dữ liệu cá nhân.';

  @override
  String get cannotOpenTheCameraYouCan =>
      'Không mở được camera. Bạn vẫn có thể chọn ảnh mã QR từ thư viện.';

  @override
  String get hahaNeedsTheCameraToScan =>
      'Haha cần quyền dùng camera để quét mã QR. Ảnh từ camera chỉ được đọc trên máy này.';

  @override
  String get allowCamera => 'Cho phép camera';

  @override
  String get theCameraPermissionIsOffTurn =>
      'Quyền camera đang bị tắt. Hãy bật Camera cho Haha trong Cài đặt.';

  @override
  String get openSettings => 'Mở cài đặt';

  @override
  String get putTheOtherPersonSQr => 'Đưa mã QR của người kia vào khung';

  @override
  String get pickAQrCodePictureFrom => 'Chọn ảnh mã QR từ thư viện';

  @override
  String get openChat => 'Mở đoạn chat';

  @override
  String get connect => 'Kết nối';

  @override
  String get confirmKey => 'Xác nhận khoá';

  @override
  String youAreBlockingUnblockThemIn(Object name) {
    return 'Bạn đang chặn $name. Bỏ chặn trong hồ sơ của họ để nhắn tin.';
  }

  @override
  String youConfirmedSKeyBefore(Object name) {
    return 'Bạn đã xác nhận khoá của $name trước đây.';
  }

  @override
  String get hahaWillOpenAChatWith =>
      'Haha sẽ mở đoạn chat với người này và báo cho họ biết bạn đã xác nhận khoá của họ.';

  @override
  String sKeyWillBeMarkedAs(Object name, Object name2) {
    return 'Khoá của $name sẽ được đánh dấu đã xác minh, và $name2 sẽ được báo rằng bạn đã xác nhận khoá của họ.';
  }

  @override
  String get couldNotConnectPleaseTryAgain =>
      'Không kết nối được. Vui lòng thử lại.';

  @override
  String get thisPersonIsAlreadyInThe => 'Người này đã ở trong nhóm.';

  @override
  String groupKeySentToPeople(int added) {
    return 'Đã gửi khoá nhóm cho $added người';
  }

  @override
  String get couldNotAddPleaseTryAgain => 'Không thêm được. Vui lòng thử lại.';

  @override
  String newGroup2(Object groupName) {
    return '$groupName · nhóm mới';
  }

  @override
  String members3(Object m, int membersLength) {
    return '$m · $membersLength thành viên';
  }

  @override
  String selectPeople(int count) {
    return 'Chọn $count người';
  }

  @override
  String addPeople(int count) {
    return 'Thêm $count người';
  }

  @override
  String get pasteAPublicKeyNpub1 => 'Dán khoá công khai (npub1...)';

  @override
  String get add => 'Thêm';

  @override
  String get contacts => 'Liên hệ';

  @override
  String get noPrivateChatsYetPasteThe =>
      'Chưa có đoạn chat riêng nào. Dán khoá công khai của người bạn muốn thêm, hoặc gửi khoá nhóm cho họ sau khi tạo.';

  @override
  String get alreadyInTheGroup => 'Đã ở trong nhóm';

  @override
  String get selected => 'Đã chọn';

  @override
  String get notSelected => 'Chưa chọn';

  @override
  String get couldNotJoinTheGroupPlease =>
      'Không tham gia được nhóm. Vui lòng thử lại.';

  @override
  String get couldNotFollowTheChannelPlease =>
      'Không theo dõi được kênh. Vui lòng thử lại.';

  @override
  String get openGroup => 'Mở nhóm';

  @override
  String get openChannel => 'Mở kênh';

  @override
  String get follow => 'Theo dõi';

  @override
  String get joinGroup => 'Tham gia nhóm';

  @override
  String get channelCode => 'Mã kênh';

  @override
  String get invalidGroupKeyCheckTheKey =>
      'Khoá nhóm không hợp lệ. Hãy kiểm tra lại khoá bạn được gửi.';

  @override
  String get invalidChannelCodeCheckTheCode =>
      'Mã kênh không hợp lệ. Hãy kiểm tra lại mã bạn được gửi.';

  @override
  String get enterTheGroupKeyYouWere =>
      'Nhập khoá nhóm bạn được gửi, hoặc quét mã QR khoá nhóm.';

  @override
  String get pasteTheChannelCodeYouWere =>
      'Dán mã kênh bạn được gửi, hoặc quét mã QR kênh.';

  @override
  String get preview => 'Xem trước';

  @override
  String get lookingForTheGroupOnThe => 'Đang tìm nhóm trên mạng Nostr…';

  @override
  String get lookingForTheChannelOnThe => 'Đang tìm kênh trên mạng Nostr…';

  @override
  String get cannotCheckRightNowCheckYour =>
      'Không kiểm tra được lúc này. Hãy kiểm tra kết nối mạng rồi thử lại.';

  @override
  String get group => 'Nhóm';

  @override
  String groupMembers2(int count) {
    return 'Nhóm · $count thành viên';
  }

  @override
  String get theKeyIsValidButNo =>
      'Khoá hợp lệ nhưng chưa thấy thông tin nhóm trên relay. Bạn vẫn xin vào được: chủ nhóm duyệt xong bạn mới đọc được tin, tên nhóm sẽ cập nhật khi có tin mới.';

  @override
  String get theCodeIsValidButNo =>
      'Mã hợp lệ nhưng chưa thấy thông tin kênh trên relay. Bạn vẫn theo dõi được; tên kênh sẽ cập nhật khi chủ kênh đăng bài.';

  @override
  String get youAreAlreadyInThisGroup => 'Bạn đã ở trong nhóm này.';

  @override
  String get youAlreadyHaveThisChannel => 'Bạn đã có kênh này.';

  @override
  String get groupMessagesAreEncryptedWithThe =>
      'Tin nhóm được mã hoá bằng khoá nhóm';

  @override
  String get onlyTheChannelOwnerCanPost => 'Chỉ chủ kênh được đăng bài';

  @override
  String get couldNotCreateTheGroupPlease =>
      'Không tạo được nhóm. Vui lòng thử lại.';

  @override
  String get couldNotCreateTheChannelPlease =>
      'Không tạo được kênh. Vui lòng thử lại.';

  @override
  String get createGroup => 'Tạo nhóm';

  @override
  String get createChannel => 'Tạo kênh';

  @override
  String get groupName => 'Tên nhóm';

  @override
  String get channelName => 'Tên kênh';

  @override
  String get exampleProjectTeam => 'Ví dụ: Nhóm dự án';

  @override
  String get exampleTeamNews => 'Ví dụ: Tin tức của nhóm';

  @override
  String get everyoneYouAddGetsTheGroup =>
      'Mỗi người được thêm sẽ nhận khoá nhóm qua tin nhắn riêng đã mã hoá. Bạn cũng có thể gửi khoá nhóm cho người khác sau khi tạo.';

  @override
  String get description => 'Mô tả';

  @override
  String get whatIsThisChannelAboutOptional =>
      'Kênh này nói về điều gì? (tuỳ chọn)';

  @override
  String get aboutPublicChannels => 'Kênh công khai';

  @override
  String get onlyYouCanPostToThis => 'Chỉ bạn được đăng bài lên kênh này.';

  @override
  String get anyoneWithTheChannelQrCode =>
      'Ai có mã QR kênh đều theo dõi và đọc được.';

  @override
  String get postsArePublicNotEncryptedLike =>
      'Bài đăng là công khai, không mã hoá như tin nhắn riêng.';

  @override
  String remove(Object name) {
    return 'Bỏ $name';
  }

  @override
  String get groupKeyCopied => 'Đã sao chép khoá nhóm';

  @override
  String get channelCodeCopied => 'Đã sao chép mã kênh';

  @override
  String get hahaGroupKey => 'Khoá nhóm Haha';

  @override
  String get hahaChannel => 'Kênh Haha';

  @override
  String joinTheGroupOnHahaOr(Object roomName, Object link, Object shareCode) {
    return 'Tham gia nhóm \"$roomName\" trên Haha: $link\nHoặc nhập khoá nhóm: $shareCode';
  }

  @override
  String followTheChannelOnHahaChannel(
    Object roomName,
    Object link,
    Object shareCode,
  ) {
    return 'Theo dõi kênh \"$roomName\" trên Haha: $link\nMã kênh: $shareCode';
  }

  @override
  String get noAppToShareWithCopy =>
      'Không có ứng dụng nào để chia sẻ. Hãy sao chép mã rồi gửi.';

  @override
  String get couldNotShareCopyTheCode =>
      'Không chia sẻ được. Hãy sao chép mã rồi gửi.';

  @override
  String get shareKey => 'Chia sẻ khoá';

  @override
  String get shareChannelCode => 'Chia sẻ mã kênh';

  @override
  String get openGroup2 => 'Vào nhóm';

  @override
  String get openChannel2 => 'Vào kênh';

  @override
  String get groupKeyQrCode => 'Mã QR khoá nhóm';

  @override
  String get anyoneWithThisKeyCanAsk =>
      'Ai có khoá này đều xin vào nhóm được; chủ nhóm duyệt rồi họ mới đọc và gửi tin. Chỉ gửi cho người bạn tin.';

  @override
  String get anyoneWhoScansThisCodeCan =>
      'Ai quét mã này đều theo dõi được kênh. Chỉ bạn được đăng bài.';

  @override
  String get anyoneWhoScansThisCodeCan2 =>
      'Ai quét mã này đều theo dõi được kênh. Chỉ chủ kênh được đăng bài.';

  @override
  String get about => 'Giới thiệu';

  @override
  String get settings => 'Cài đặt';

  @override
  String get privateMessagingOverNostr => 'Nhắn tin riêng tư qua Nostr';

  @override
  String get version100 => 'Phiên bản 1.0.0';

  @override
  String get aboutHaha => 'VỀ HAHA';

  @override
  String get messagingOverTheInternet => 'Nhắn tin qua Internet';

  @override
  String get messagesGoThroughTheNostrNetwork =>
      'Gửi tin qua mạng Nostr trên Internet. Không cần máy chủ riêng, không dùng Bluetooth.';

  @override
  String get privateGroupChats => 'Nhóm chat riêng tư';

  @override
  String get createGroupsInviteFriendsWithThe =>
      'Tạo nhóm và thêm bạn bè, hoặc chia sẻ khoá nhóm: chủ nhóm duyệt người xin vào. Tin nhóm được mã hoá.';

  @override
  String get endToEndEncryption => 'Mã hoá đầu cuối';

  @override
  String get privateMessagesAreEncryptedOnlyYou =>
      'Tin nhắn riêng được mã hoá, chỉ bạn và người nhận đọc được.';

  @override
  String get noTracking => 'Không theo dõi';

  @override
  String get noAccountNoPhoneNumberNo =>
      'Không tài khoản, không số điện thoại, không thu thập dữ liệu.';

  @override
  String get howToUse => 'CÁCH DÙNG';

  @override
  String get tapThePenButtonToWrite => 'Chạm nút bút để nhắn tin mới';

  @override
  String get tapThePersonIconToSee =>
      'Chạm biểu tượng người để xem khoá của bạn';

  @override
  String get tapTheRedToResendA => 'Chạm dấu ! đỏ để gửi lại tin nhắn bị lỗi';

  @override
  String get tapTheLogo3TimesTo => 'Chạm logo 3 lần để xoá toàn bộ dữ liệu';

  @override
  String get switchBackToHaha => 'Đổi lại thành Haha?';

  @override
  String switchTo(Object label) {
    return 'Đổi thành $label?';
  }

  @override
  String onTheHomeScreenHahaWill(Object label, Object label2) {
    return 'Trên màn hình chính, Haha sẽ hiện là \"$label\" với biểu tượng này. Biểu tượng cũ có thể biến mất khỏi màn hình chính: tìm \"$label2\" trong danh sách ứng dụng rồi kéo ra màn hình chính.';
  }

  @override
  String get switchText => 'Đổi';

  @override
  String switchedTo(Object label) {
    return 'Đã đổi thành $label';
  }

  @override
  String get couldNotChangeTheIconTry =>
      'Không đổi được biểu tượng. Thử lại sau.';

  @override
  String get changeHahaSNameAndIcon =>
      'Đổi tên và biểu tượng của Haha trên màn hình chính, để người nhìn lướt qua điện thoại không biết đây là ứng dụng nhắn tin. Bên trong vẫn là Haha.';

  @override
  String get shownOnTheHomeScreenAs => 'Hiện trên màn hình chính là';

  @override
  String get notificationsAndAndroidSettingsAppsStill =>
      'Thông báo và mục Ứng dụng trong Cài đặt của Android vẫn ghi \"Haha\". Xoá toàn bộ dữ liệu sẽ đưa biểu tượng về Haha.';

  @override
  String get appIcon => 'Biểu tượng ứng dụng';

  @override
  String get youWillGetMessagesFilesAnd2 =>
      'Bạn sẽ nhận lại tin nhắn, file và lời mời của người này. Tin họ gửi lúc bị chặn không quay lại.';

  @override
  String unblocked(Object displayName) {
    return 'Đã bỏ chặn $displayName';
  }

  @override
  String get keyBlocked => 'Đã chặn khoá này';

  @override
  String get hahaIgnoresEveryMessageFileFriend =>
      'Haha bỏ qua mọi tin nhắn, file, lời mời kết bạn và lời mời vào nhóm của người bị chặn, không báo cho họ biết. Chặn vẫn giữ khi bạn xoá đoạn chat.';

  @override
  String get blockAKey => 'Chặn một khoá';

  @override
  String blocked2(Object peopleLength) {
    return 'ĐÃ CHẶN ($peopleLength)';
  }

  @override
  String get nobodyBlocked => 'Chưa chặn ai.';

  @override
  String get thisIsNotANostrPublic =>
      'Đây không phải khoá công khai Nostr (npub…)';

  @override
  String get thisIsYourOwnKey => 'Đây là khoá của chính bạn';

  @override
  String get blockedUsers => 'Người dùng đã chặn';

  @override
  String get relaysInUse => 'Relay đang dùng';

  @override
  String connectedToRelays(Object connectedCount, Object relaysLength) {
    return 'Đang kết nối $connectedCount/$relaysLength relay';
  }

  @override
  String get lookingForNewRelays => 'Đang tìm relay mới…';

  @override
  String get updatesItselfEveryWeek => 'Tự cập nhật mỗi tuần';

  @override
  String builtInRelays(Object builtInLength) {
    return 'Relay có sẵn ($builtInLength)';
  }

  @override
  String get noRelays => 'Không có relay nào';

  @override
  String yourRelays(Object mineLength, Object maxUserRelays) {
    return 'Relay bạn thêm ($mineLength/$maxUserRelays)';
  }

  @override
  String foundRelays(Object foundLength) {
    return 'Relay tự tìm ($foundLength)';
  }

  @override
  String get lookingForFastRelaysOnNostr =>
      'Đang tìm relay nhanh từ nostr.watch…';

  @override
  String get noRelayFasterThan1000Ms =>
      'Chưa tìm được relay nào nhanh hơn 1000 ms';

  @override
  String get hahaAlwaysUsesIts5Built =>
      'Haha luôn dùng 5 relay có sẵn để mọi người dùng Haha gặp được nhau, và mỗi tuần tự tìm thêm relay có thời gian phản hồi dưới 1000 ms từ nostr.watch. Bạn tự thêm được tối đa 10 relay của mình (ví dụ relay riêng); relay bạn thêm luôn được dùng và được ghi vào danh sách hộp thư để người khác gửi tin cho bạn tới đó. Haha kết nối ít nhất 5, nhiều nhất 20 relay.';

  @override
  String get theTorNetworkIsOnlyUsed =>
      'Mạng Tor chỉ dùng cho kết nối tới relay (tin nhắn, nhóm, kênh). File đi thẳng giữa hai máy (đã mã hoá đầu cuối) nên máy bên kia thấy địa chỉ IP của bạn; Haha hỏi trước mỗi lần gửi hoặc nhận file.';

  @override
  String get directConnectionToRelays => 'Kết nối thẳng tới relay';

  @override
  String get throughTheTorNetworkRelaysCannot =>
      'Qua mạng Tor: relay không thấy địa chỉ IP của bạn';

  @override
  String get connectingToTheTorNetworkThe2 =>
      'Đang kết nối mạng Tor… Lần đầu có thể mất vài phút';

  @override
  String get cannotReachTheTorNetworkYet =>
      'Chưa kết nối được mạng Tor, Haha đang thử lại';

  @override
  String get throughTheTorNetwork => 'Qua mạng Tor';

  @override
  String get neverUpdated => 'Chưa cập nhật lần nào';

  @override
  String lastTime(Object last) {
    return 'Lần gần nhất: $last';
  }

  @override
  String nextTime(Object next) {
    return 'Lần sau: $next';
  }

  @override
  String get lastTimeNostrWatchCouldNot =>
      'Lần trước không lấy được dữ liệu nostr.watch, đã dùng relay dự phòng';

  @override
  String relayAdded(Object host) {
    return 'Đã thêm relay $host';
  }

  @override
  String relayRemoved(Object host) {
    return 'Đã bỏ relay $host';
  }

  @override
  String get couldNotRemoveTheRelayTry => 'Không bỏ được relay. Thử lại sau.';

  @override
  String removeRelay(Object host) {
    return 'Bỏ relay $host';
  }

  @override
  String relaysAddedAlready(Object maxUserRelays) {
    return 'Đã đủ $maxUserRelays relay';
  }

  @override
  String get addRelay => 'Thêm relay';

  @override
  String get removeARelayToAddAnother => 'Bỏ bớt một relay để thêm relay khác';

  @override
  String get connected => 'Đã kết nối';

  @override
  String get connecting2 => 'Đang kết nối';

  @override
  String get notConnected => 'Chưa kết nối được';

  @override
  String get backup => 'Dự phòng';

  @override
  String get appearance => 'GIAO DIỆN';

  @override
  String get system => 'Hệ thống';

  @override
  String get light => 'Sáng';

  @override
  String get dark => 'Tối';

  @override
  String get language => 'NGÔN NGỮ';

  @override
  String get appLanguage => 'Ngôn ngữ ứng dụng';

  @override
  String get options => 'TUỲ CHỌN';

  @override
  String get keepTheRelayConnectionWhenThe =>
      'Giữ kết nối relay khi đóng ứng dụng';

  @override
  String get hideMessageContentOnTheLock =>
      'Ẩn nội dung tin nhắn trên màn hình khoá';

  @override
  String get torNetwork => 'Mạng Tor';

  @override
  String get messagesGoThroughTorToHide =>
      'Tin nhắn đi qua Tor để ẩn địa chỉ IP. Gửi file thẳng thì hỏi trước';

  @override
  String get disguiseAsNotepadWeatherCalendarOr =>
      'Nguỵ trang thành Notepad, Weather, Calendar hoặc Recorder';

  @override
  String showingAsOnTheHomeScreen(Object label) {
    return 'Đang hiện là $label trên màn hình chính';
  }

  @override
  String get nobodyBlockedBlockAKeyTo =>
      'Chưa chặn ai. Chặn một khoá để không nhận tin của họ';

  @override
  String notReceivingMessagesFilesAndInvites(int count) {
    return 'Không nhận tin, file và lời mời của $count người';
  }

  @override
  String get appPermissions => 'Quyền của ứng dụng';

  @override
  String get checkTheNotificationAndBackgroundPermissions =>
      'Kiểm tra lại quyền thông báo và chạy nền';

  @override
  String get status => 'TRẠNG THÁI';

  @override
  String get hahaPicksThemEveryWeekYou =>
      'Haha tự chọn mỗi tuần, bạn thêm được relay riêng';

  @override
  String get deleteAllData2 => 'Xoá toàn bộ dữ liệu';

  @override
  String get sameAsTappingTheLogo3 =>
      'Giống chạm logo 3 lần. Không thể hoàn tác.';

  @override
  String get connectingToTheTorNetwork => 'Đang kết nối mạng Tor…';

  @override
  String get theFirstTimeCanTakeA => 'Lần đầu có thể mất vài phút';

  @override
  String get cannotReachTheTorNetwork => 'Chưa kết nối được mạng Tor';

  @override
  String get hahaWillTryAgainByItself =>
      'Haha sẽ tự thử lại. Kiểm tra Wi-Fi hoặc dữ liệu di động';

  @override
  String get torIsHidingYourIpAddress => 'Tor đang ẩn địa chỉ IP của bạn';

  @override
  String get receivingMessagesOverTheNostrNetwork =>
      'Đang nhận tin nhắn qua mạng Nostr';

  @override
  String get connectingToTheNostrNetworkThrough =>
      'Đang kết nối tới mạng Nostr qua Tor';

  @override
  String get connectingToTheNostrNetwork => 'Đang kết nối tới mạng Nostr';

  @override
  String get disconnected => 'Mất kết nối';

  @override
  String get checkWiFiOrMobileData => 'Kiểm tra Wi-Fi hoặc dữ liệu di động';

  @override
  String get yourSecretKeyYourIdentityAll =>
      'Khoá bí mật (danh tính của bạn), tất cả đoạn chat, nhóm, kênh, các file đã lưu trong Download/Haha và mọi cài đặt trên điện thoại này sẽ bị xoá. Haha trở về như mới cài đặt. Không thể hoàn tác.';

  @override
  String get torIsReady => 'Tor đã sẵn sàng';

  @override
  String get connectingToTheTorNetwork2 => 'Đang kết nối mạng Tor';

  @override
  String get waitingForTor => 'Đang chờ Tor';

  @override
  String get openSourcePrivateDecentralized =>
      'Mã nguồn mở  ·  Riêng tư  ·  Phi tập trung';

  @override
  String get removeThisRelay => 'Bỏ relay này?';

  @override
  String hahaWillDisconnectFromAndRemove(Object host) {
    return 'Haha sẽ ngắt kết nối tới $host và bỏ relay này khỏi danh sách hộp thư của bạn. Tin nhắn vẫn đi qua các relay khác.';
  }

  @override
  String get removeRelay2 => 'Bỏ relay';

  @override
  String get couldNotCheckTheRelayTry =>
      'Không kiểm tra được relay. Thử lại sau.';

  @override
  String get couldNotAddTheRelayTry => 'Không thêm được relay. Thử lại sau.';

  @override
  String get thisRelayDoesNotAcceptMessages =>
      'Relay này không nhận tin của người chưa đăng nhập (relay riêng, trả phí hoặc chỉ cho thành viên). Chỉ thêm khi relay cho phép khoá của bạn, nếu không tin nhắn sẽ không đi qua relay này.';

  @override
  String get checkingTheRelay => 'Đang kiểm tra relay…';

  @override
  String get typeTheAddressInAnyForm =>
      'Gõ địa chỉ dạng nào cũng được (relay.example.com, wss://…, ws://10.0.2.2:7000…). Haha thử kết nối và gửi một tin tạm trước, chỉ thêm relay kết nối được. Relay bạn thêm luôn được dùng và được ghi vào danh sách hộp thư, để người khác gửi tin cho bạn tới đó.';

  @override
  String get addAnyway => 'Vẫn thêm';

  @override
  String get checkAndAdd => 'Kiểm tra và thêm';

  @override
  String get theFileChangedWhileItWas => 'File thay đổi trong lúc mã hoá';

  @override
  String get theEncryptedFileWasCutShort => 'Khối mã hoá bị cắt cụt';

  @override
  String get theEncryptedFileIsDamagedOr => 'Khối mã hoá bị hỏng hoặc sai khoá';

  @override
  String get theEncryptedFileIsTooShort => 'Khối mã hoá quá ngắn';

  @override
  String get notAHahaFile => 'Không phải file Haha';

  @override
  String unsupportedFileVersion(Object magicLength) {
    return 'Phiên bản file không hỗ trợ: $magicLength';
  }

  @override
  String invalidChunkSize(Object chunkSize) {
    return 'Cỡ đoạn không hợp lệ: $chunkSize';
  }

  @override
  String get attachment => 'File đính kèm';

  @override
  String file2(Object fileName) {
    return 'File: $fileName';
  }

  @override
  String get signalTooLong => 'Tín hiệu quá dài';

  @override
  String get thisIsYourOwnKey2 => 'Đây là khoá của chính mình';

  @override
  String get emptyMessage => 'Tin nhắn trống';

  @override
  String get messageTooLong => 'Tin nhắn quá dài';

  @override
  String get theFileIsNotReadyTo => 'File chưa sẵn sàng để gửi';

  @override
  String get fileInformationTooLong => 'Thông tin file quá dài';

  @override
  String get theProxySentUnexpectedDataBefore =>
      'Proxy gửi dữ liệu lạ trước TLS';

  @override
  String get tlsHandshakeTimedOut => 'Hết thời gian bắt tay TLS';

  @override
  String get invalidAddress => 'Địa chỉ không hợp lệ';

  @override
  String get hostNameTooLong => 'Tên máy quá dài';

  @override
  String get invalidCircuitIsolationKey => 'Khoá tách mạch không hợp lệ';

  @override
  String get proxyTimedOut => 'Hết thời gian chờ proxy';

  @override
  String get theProxyIsNotSocks5 => 'Proxy không phải SOCKS5';

  @override
  String get theProxyRefusedTheLoginMethod => 'Proxy từ chối cách đăng nhập';

  @override
  String get theProxyWantsAPassword => 'Proxy đòi mật khẩu';

  @override
  String get theProxyRefusedTheLogin => 'Proxy từ chối đăng nhập';

  @override
  String get theProxyChoseAnUnsupportedLogin =>
      'Proxy chọn cách đăng nhập không hỗ trợ';

  @override
  String get badSocks5Reply => 'Trả lời SOCKS5 sai';

  @override
  String get generalProxyError => 'Lỗi chung của proxy';

  @override
  String get theProxyDoesNotAllowThe => 'Proxy không cho phép kết nối';

  @override
  String get networkUnreachable => 'Mạng không tới được';

  @override
  String get hostUnreachable => 'Máy chủ không tới được';

  @override
  String get connectionRefusedByTheHost => 'Máy chủ từ chối kết nối';

  @override
  String get connectionThroughTorTimedOut => 'Hết thời gian kết nối qua Tor';

  @override
  String get theProxyDoesNotSupportThe => 'Proxy không hỗ trợ lệnh';

  @override
  String get theProxyDoesNotSupportThe2 => 'Proxy không hỗ trợ kiểu địa chỉ';

  @override
  String theProxyReturnedError(Object code) {
    return 'Proxy trả lỗi $code';
  }

  @override
  String proxyConnectionError(Object error) {
    return 'Lỗi kết nối proxy: $error';
  }

  @override
  String get theProxyClosedTheConnection => 'Proxy đóng kết nối';

  @override
  String get nostrwatchexceptionNostrWatchDidNotAnswer =>
      'NostrWatchException: nostr.watch không trả lời';

  @override
  String get enterARelayAddress => 'Hãy nhập địa chỉ relay.';

  @override
  String get theRelayAddressIsTooLong => 'Địa chỉ relay quá dài.';

  @override
  String get theRelayAddressMustStartWith =>
      'Địa chỉ relay phải bắt đầu bằng wss://, ws://, https:// hoặc http://.';

  @override
  String get invalidRelayAddressExampleWssRelay =>
      'Địa chỉ relay không hợp lệ. Ví dụ: wss://relay.example.com hoặc ws://10.0.2.2:7000';

  @override
  String get thisRelayIsAlreadyBuiltInto => 'Relay này đã có sẵn trong Haha.';

  @override
  String get youAlreadyAddedThisRelay => 'Bạn đã thêm relay này rồi.';

  @override
  String youCanAddAtMostRelays(Object maxUserRelays) {
    return 'Chỉ thêm được tối đa $maxUserRelays relay.';
  }

  @override
  String get groupNotFound => 'Không tìm thấy nhóm này';

  @override
  String aGroupHasAtMostMembers(Object maxGroupMembers) {
    return 'Nhóm tối đa $maxGroupMembers thành viên';
  }

  @override
  String get giveTheChannelAName => 'Hãy đặt tên kênh';

  @override
  String get invalidChannelCode => 'Mã kênh không hợp lệ';

  @override
  String get thisIsYourOwnPublicKey2 =>
      'Đây là khoá công khai của chính bạn, không phải mã kênh';

  @override
  String get channel => 'Kênh';

  @override
  String get notAChannel => 'Không phải kênh';

  @override
  String get giveTheGroupAName => 'Hãy đặt tên nhóm';

  @override
  String get theGroupKeyDoesNotMatch => 'Khoá nhóm không khớp';

  @override
  String get notAGroup => 'Không phải nhóm';

  @override
  String get groupOrChannelNotFound => 'Không tìm thấy nhóm hoặc kênh này';

  @override
  String get aMember => 'Một thành viên';

  @override
  String get aMember2 => 'một thành viên';

  @override
  String get you2 => 'bạn';

  @override
  String get youCreatedTheGroup => 'Bạn đã tạo nhóm';

  @override
  String get youJoinedTheGroupWithThe => 'Bạn đã tham gia nhóm bằng khoá nhóm';

  @override
  String addedYouToTheGroup(Object actor) {
    return '$actor đã thêm bạn vào nhóm';
  }

  @override
  String joinedTheGroup(Object actor) {
    return '$actor đã tham gia nhóm';
  }

  @override
  String leftTheGroup(Object actor) {
    return '$actor đã rời nhóm';
  }

  @override
  String andOthers(Object join, int namesLength) {
    return '$join và $namesLength người khác';
  }

  @override
  String added(Object actor, Object shown) {
    return '$actor đã thêm $shown';
  }

  @override
  String get youCreatedTheChannelOnlyYou =>
      'Bạn đã tạo kênh · chỉ bạn được đăng bài';

  @override
  String get youAreFollowingThisChannel => 'Bạn đang theo dõi kênh này';

  @override
  String get couldNotOpenTheFilePicker => 'Không mở được trình chọn file.';

  @override
  String get onlyFriendsCanSendEachOther3 =>
      'Chỉ bạn bè mới gửi file cho nhau được. Hãy kết bạn trước.';

  @override
  String get invalidReceiver => 'Người nhận không hợp lệ.';

  @override
  String get theOriginalFileIsGoneCancel =>
      'Không còn file gốc để gửi lại. Hãy huỷ tin này và chọn lại file.';

  @override
  String get noIdentityYet => 'Chưa có danh tính.';

  @override
  String get thisFileWasSentThroughThe =>
      'File này được gửi qua dịch vụ lưu file cũ, Haha không còn tải được.';

  @override
  String get thisFileIsBeingSaved => 'File này đang được lưu.';

  @override
  String get messageNotFound => 'Không tìm thấy tin nhắn.';

  @override
  String get theFileHasNotFinishedDownloading => 'File chưa tải xong.';

  @override
  String get theFileWasRemovedFromThe =>
      'File đã bị xoá khỏi bộ nhớ đệm, Haha sẽ nhận lại khi máy người gửi mở Haha.';

  @override
  String get thisPhoneNoLongerHasA => 'Máy không còn giữ bản sao của file này.';

  @override
  String get couldNotWriteToThePhone =>
      'Không ghi được vào bộ nhớ máy. Kiểm tra dung lượng trống.';

  @override
  String get couldNotDecryptTheFileIt =>
      'Không giải mã được file: file bị hỏng hoặc không phải gửi cho bạn.';

  @override
  String get noIdentityToSendMessagesYet => 'Chưa có danh tính để gửi tin nhắn';

  @override
  String get youHaveANewMessage => 'Bạn có tin nhắn mới';

  @override
  String get theTorNetworkIsNotReady => 'Mạng Tor chưa sẵn sàng. Thử lại sau.';

  @override
  String get noIdentityToUseGroupsAnd =>
      'Chưa có danh tính để dùng nhóm và kênh';

  @override
  String get youWillAlsoNoLongerBe => 'Hai bạn cũng không còn là bạn bè. ';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get qrAddFriend => 'Kết bạn';

  @override
  String get qrAcceptFriend => 'Đồng ý kết bạn';

  @override
  String qrAddFriendQuestion(Object name, Object name2) {
    return 'Kết bạn với $name? Haha sẽ gửi lời mời kết bạn và báo cho $name2 biết bạn đã xác nhận khoá của họ. Khi họ đồng ý, hai bạn gửi file thẳng cho nhau được.';
  }

  @override
  String qrAcceptFriendQuestion(Object name) {
    return '$name đã mời bạn kết bạn. Đồng ý để hai bạn gửi file thẳng cho nhau?';
  }

  @override
  String qrAlreadyFriends(Object name) {
    return 'Bạn và $name đã là bạn bè.';
  }

  @override
  String qrRequestPending(Object name) {
    return 'Bạn đã gửi lời mời kết bạn, đang chờ $name đồng ý.';
  }

  @override
  String get qrAddFriendFailed =>
      'Không gửi được lời mời kết bạn. Vui lòng thử lại.';

  @override
  String get groupNotMember => 'Bạn chưa được chủ nhóm duyệt vào nhóm này';

  @override
  String get groupOwnerOnly => 'Chỉ chủ nhóm được làm việc này';

  @override
  String get groupCannotRemoveSelf =>
      'Chủ nhóm không tự xoá mình khỏi nhóm được';

  @override
  String get lineRequestedMe =>
      'Bạn đã gửi yêu cầu tham gia, đang chờ chủ nhóm duyệt';

  @override
  String lineRequest(Object actor) {
    return '$actor xin tham gia nhóm';
  }

  @override
  String lineApprovedMe(Object actor) {
    return '$actor đã duyệt bạn vào nhóm';
  }

  @override
  String lineDeclinedMe(Object actor) {
    return '$actor đã từ chối yêu cầu tham gia của bạn';
  }

  @override
  String lineRemovedMe(Object actor) {
    return '$actor đã xoá bạn khỏi nhóm';
  }

  @override
  String lineRemoved(Object actor, Object shown) {
    return '$actor đã xoá $shown khỏi nhóm';
  }

  @override
  String lineRekey(Object actor) {
    return '$actor đã đổi khoá nhóm';
  }

  @override
  String get lineRekeyMe => 'Bạn đã đổi khoá nhóm';

  @override
  String get lineDissolvedMe => 'Bạn đã xoá nhóm';

  @override
  String lineDissolved(String actor) {
    return '$actor đã xoá nhóm';
  }

  @override
  String get roomDissolvedSubtitle => 'Nhóm riêng tư · đã bị xoá';

  @override
  String get roomDissolvedBanner =>
      'Nhóm này đã bị xoá. Tin nhắn cũ vẫn ở trên máy, không ai gửi được nữa.';

  @override
  String get deleteGroupForEveryone => 'Xoá nhóm với mọi người';

  @override
  String get deleteGroupForEveryoneSubtitle =>
      'Tin nhắn vẫn ở trên máy của từng người';

  @override
  String get deleteGroupQuestion => 'Xoá nhóm với mọi người?';

  @override
  String get deleteGroupMessage =>
      'Không ai gửi tin vào nhóm được nữa. Haha yêu cầu các relay xoá dữ liệu của nhóm; tin nhắn vẫn ở trên máy của từng thành viên. Không hoàn tác được.';

  @override
  String get groupDeleted => 'Đã xoá nhóm';

  @override
  String get theOwner => 'Chủ nhóm';

  @override
  String get roomPendingBanner =>
      'Đang chờ chủ nhóm duyệt. Bạn chưa xem hay gửi được tin nhắn trong nhóm này.';

  @override
  String get roomDeclinedBanner =>
      'Chủ nhóm đã từ chối yêu cầu tham gia. Bạn có thể xoá nhóm này khỏi máy.';

  @override
  String get roomRemovedBanner =>
      'Bạn đã bị xoá khỏi nhóm này. Tin nhắn cũ vẫn ở trên máy, bạn không gửi được nữa.';

  @override
  String roomRequestsBanner(int count) {
    return '$count người xin tham gia nhóm · Chạm để duyệt';
  }

  @override
  String roomJoinRequests(int count) {
    return 'Yêu cầu tham gia · $count';
  }

  @override
  String get roomApprove => 'Duyệt';

  @override
  String get roomDecline => 'Từ chối';

  @override
  String get roomRemoveMember => 'Xoá khỏi nhóm';

  @override
  String roomRemoveMemberQuestion(Object name) {
    return 'Xoá $name khỏi nhóm?';
  }

  @override
  String roomRemoveMemberMessage(Object name) {
    return 'Nhóm sẽ có khoá mới, gửi riêng cho các thành viên còn lại. $name không đọc được tin nhắn mới nữa.';
  }

  @override
  String get roomRotateKey => 'Đổi khoá nhóm';

  @override
  String roomRotateKeySubtitle(Object epoch) {
    return 'Tạo khoá mới và gửi riêng cho mọi thành viên · Khoá $epoch';
  }

  @override
  String get roomRotateKeyQuestion => 'Đổi khoá nhóm?';

  @override
  String get roomRotateKeyMessage =>
      'Haha tạo khoá nhóm mới và gửi riêng cho từng thành viên. Khoá cũ và mã QR cũ không vào nhóm được nữa. Haha cũng tự đổi khoá mỗi 24 giờ.';

  @override
  String get roomKeyChanged => 'Đã đổi khoá nhóm';

  @override
  String roomMemberRemoved(Object name) {
    return 'Đã xoá $name khỏi nhóm';
  }

  @override
  String roomRequestApproved(Object name) {
    return 'Đã duyệt $name vào nhóm';
  }

  @override
  String roomRequestDeclined(Object name) {
    return 'Đã từ chối $name';
  }

  @override
  String get roomActionFailed => 'Không thực hiện được. Vui lòng thử lại.';

  @override
  String get joinRequestSent =>
      'Đã gửi yêu cầu tham gia. Chủ nhóm duyệt xong bạn mới xem và gửi tin được.';

  @override
  String get roomPendingSubtitle => 'Nhóm riêng tư · đang chờ duyệt';

  @override
  String get roomDeclinedSubtitle => 'Nhóm riêng tư · bị từ chối';

  @override
  String get roomRemovedSubtitle => 'Nhóm riêng tư · đã bị xoá khỏi nhóm';

  @override
  String get deleteGroupFromPhone => 'Xoá nhóm khỏi máy';

  @override
  String get mediaPlayVideo => 'Phát video';

  @override
  String get mediaPlayAudio => 'Phát âm thanh';

  @override
  String get mediaPlay => 'Phát';

  @override
  String get mediaPause => 'Tạm dừng';

  @override
  String mediaPreparing(Object percent) {
    return 'Đang giải mã $percent%';
  }

  @override
  String get mediaNotReady => 'File chưa sẵn sàng để phát.';

  @override
  String get mediaCannotPlay => 'Không phát được file này.';

  @override
  String get noRouteWhy => 'Vì sao chưa nối thẳng được?';

  @override
  String get noRouteTitle => 'Chưa nối thẳng được';

  @override
  String get noRouteBody =>
      'Haha chỉ gửi file thẳng giữa hai máy, không qua máy chủ trung gian nào giữ hay chuyển dữ liệu. Lần này cả hai mạng đều chặn kết nối đi vào (NAT đối xứng hoặc NAT của nhà mạng), nên chưa có đường thẳng.\n\nHaha tự thử lại khi mạng đổi và mỗi 5 phút. Bạn có thể giúp bằng cách: dùng Wi-Fi khác hoặc dữ liệu di động, bật IPv6 trên router, bật UPnP trên router nhà, hoặc để hai máy dùng cùng một mạng Wi-Fi.';

  @override
  String get replyMissing => 'Tin nhắn gốc không còn trên máy';

  @override
  String get actionReply => 'Trả lời';

  @override
  String replyingTo(Object name) {
    return 'Đang trả lời $name';
  }

  @override
  String get cancelReply => 'Huỷ trả lời';

  @override
  String reactionsLabel(Object emoji, Object count) {
    return '$emoji $count';
  }

  @override
  String reactWith(Object emoji) {
    return 'Thả cảm xúc $emoji';
  }

  @override
  String get lockBiometricReason => 'Mở khoá Haha';

  @override
  String get lockWrongPin => 'Sai mã PIN. Thử lại.';

  @override
  String lockTooManyTries(Object seconds) {
    return 'Sai quá nhiều lần. Thử lại sau $seconds giây.';
  }

  @override
  String get lockEnterPin => 'Nhập mã PIN của Haha';

  @override
  String get lockUseBiometric => 'Mở bằng vân tay hoặc khuôn mặt';

  @override
  String lockDigitsEntered(Object count) {
    return 'Đã nhập $count trên 6 số';
  }

  @override
  String get lockDelete => 'Xoá số';

  @override
  String get lockPinsDiffer =>
      'Hai lần nhập không giống nhau. Chọn lại mã PIN.';

  @override
  String get lockSetPinTitle => 'Mã PIN khoá ứng dụng';

  @override
  String get lockChoosePin => 'Chọn mã PIN 6 số';

  @override
  String get lockRepeatPin => 'Nhập lại mã PIN';

  @override
  String get lockConfirmTitle => 'Xác nhận mã PIN';

  @override
  String get security => 'BẢO MẬT';

  @override
  String get settingsAppLock => 'Khoá ứng dụng';

  @override
  String get settingsAppLockSubtitle =>
      'Hỏi mã PIN 6 số khi mở Haha và khi quay lại sau 30 giây';

  @override
  String get settingsChangePin => 'Đổi mã PIN';

  @override
  String get settingsBiometric => 'Mở khoá bằng vân tay / khuôn mặt';

  @override
  String get settingsBiometricSubtitle => 'Vẫn dùng được mã PIN';

  @override
  String get settingsBiometricMissing => 'Máy chưa cài vân tay hoặc khuôn mặt';

  @override
  String get settingsScreenshotBlock => 'Chặn chụp màn hình';

  @override
  String get settingsScreenshotBlockSubtitle =>
      'Không chụp hay quay màn hình Haha được, ẩn nội dung trong danh sách ứng dụng gần đây';

  @override
  String get lockOn => 'Đã bật khoá ứng dụng';

  @override
  String get lockOff => 'Đã tắt khoá ứng dụng';

  @override
  String get pinChanged => 'Đã đổi mã PIN';

  @override
  String get latencyNone => 'không phản hồi';

  @override
  String latencyMs(Object ms) {
    return '$ms ms';
  }

  @override
  String get notifMarkRead => 'Đã đọc';

  @override
  String get notifReply => 'Trả lời';

  @override
  String get notifReplyHint => 'Nhắn tin...';

  @override
  String get nativeChannelMessages => 'Tin nhắn';

  @override
  String get nativeChannelMessagesDescription =>
      'Thông báo khi có tin nhắn mới';

  @override
  String get nativeChannelKeepAlive => 'Chạy nền';

  @override
  String get nativeChannelKeepAliveDescription =>
      'Giữ kết nối để nhận tin nhắn khi đóng ứng dụng';

  @override
  String get nativeKeepAlive => 'Haha đang chạy nền để nhận tin nhắn';

  @override
  String permissionStateOn(Object name) {
    return '$name: đang bật';
  }

  @override
  String permissionStateOff(Object name) {
    return '$name: đang tắt';
  }

  @override
  String fileMessageText(Object fileName) {
    return 'File $fileName, gửi thẳng qua Haha';
  }

  @override
  String get colorTheme => 'Màu giao diện';

  @override
  String get colorThemeHahaBlue => 'Xanh Haha (mặc định)';

  @override
  String get colorThemeCustomSolid => 'Màu đơn tự chọn';

  @override
  String get colorThemeCustomGradient => 'Chuyển màu tự chọn';

  @override
  String get colorThemeIntro =>
      'Chọn một màu đơn hoặc dải chuyển màu cho nút, liên kết, bong bóng tin nhắn của bạn và nền đoạn chat. Sáng / tối vẫn chọn ở Cài đặt.';

  @override
  String get colorThemeSolid => 'Màu đơn';

  @override
  String get colorThemeGradient => 'Chuyển màu';

  @override
  String get colorThemePreview => 'Xem trước';

  @override
  String get colorThemePreviewIncoming => 'Chào bạn! Màu mới thế nào?';

  @override
  String get colorThemePreviewOutgoing => 'Đẹp lắm, mình thích!';

  @override
  String get colorThemePreviewButton => 'Nút chính';

  @override
  String get colorThemePresets => 'Mẫu có sẵn';

  @override
  String get colorThemeCustom => 'Tự chọn';

  @override
  String get colorThemeColors => 'Các màu';

  @override
  String colorThemeColorN(Object n) {
    return 'Màu $n';
  }

  @override
  String get colorThemeAddColor => 'Thêm màu';

  @override
  String colorThemeRemoveColor(Object n) {
    return 'Bỏ màu $n';
  }

  @override
  String get colorThemeDirection => 'Hướng chuyển màu';

  @override
  String get gradientDiagonal => 'Chéo xuống';

  @override
  String get gradientHorizontal => 'Ngang';

  @override
  String get gradientVertical => 'Dọc';

  @override
  String get gradientDiagonalUp => 'Chéo lên';

  @override
  String get colorThemeReset => 'Về màu mặc định';

  @override
  String get colorPickerTitle => 'Chọn màu';

  @override
  String get colorPickerHue => 'Sắc màu';

  @override
  String get colorPickerSaturation => 'Độ đậm';

  @override
  String get colorPickerBrightness => 'Độ sáng';

  @override
  String get colorPickerHex => 'Mã màu (hex)';

  @override
  String get colorPickerHexInvalid => 'Nhập 6 chữ số hex, ví dụ 2AABEE';

  @override
  String get colorPickerAdjusted =>
      'Màu này quá sáng hoặc quá tối nên được chỉnh nhẹ để chữ trắng vẫn dễ đọc.';

  @override
  String get themeBlue => 'Xanh dương';

  @override
  String get themeIndigo => 'Chàm';

  @override
  String get themePurple => 'Tím';

  @override
  String get themePink => 'Hồng';

  @override
  String get themeRed => 'Đỏ';

  @override
  String get themeOrange => 'Cam';

  @override
  String get themeGreen => 'Xanh lá';

  @override
  String get themeTeal => 'Xanh mòng két';

  @override
  String get themeSlate => 'Xám xanh';

  @override
  String get themeHahaSky => 'Trời Haha';

  @override
  String get themeViolet => 'Tím violet';

  @override
  String get themeSunset => 'Hoàng hôn';

  @override
  String get themeForest => 'Rừng xanh';

  @override
  String get themeBerry => 'Quả mọng';

  @override
  String get themeAurora => 'Cực quang';

  @override
  String get themeOcean => 'Đại dương';

  @override
  String get themeNight => 'Màn đêm';

  @override
  String colorThemeInUse(Object name) {
    return 'Đang dùng: $name';
  }

  @override
  String get aboutPublicChannelsText =>
      'Đăng tin cho mọi người theo dõi bằng mã kênh. Chỉ chủ kênh đăng được, tin không hết hạn.';

  @override
  String get aboutDirectFiles => 'Gửi file thẳng';

  @override
  String get aboutDirectFilesText =>
      'File mọi loại, mọi kích thước đi thẳng giữa máy của hai người bạn, không qua máy chủ nào.';

  @override
  String get tipHoldMessage => 'Nhấn giữ tin nhắn để trả lời hoặc thả cảm xúc';

  @override
  String lockTooManyTriesMinutes(Object minutes) {
    return 'Sai quá nhiều lần. Thử lại sau $minutes phút.';
  }
}
