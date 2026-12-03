import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @hahaCouldNotStart.
  ///
  /// In vi, this message translates to:
  /// **'Không khởi động được Haha'**
  String get hahaCouldNotStart;

  /// No description provided for @allDataWasDeletedANew.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá toàn bộ dữ liệu. Haha đã trở về như mới cài đặt.'**
  String get allDataWasDeletedANew;

  /// No description provided for @wipeNotCompleteSomeDataMay.
  ///
  /// In vi, this message translates to:
  /// **'Xoá chưa hoàn tất, một số dữ liệu có thể còn. Chạm logo 3 lần để thử lại.'**
  String get wipeNotCompleteSomeDataMay;

  /// No description provided for @deleteAllData.
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu?'**
  String get deleteAllData;

  /// No description provided for @yourIdentityKeysMessagesAndFiles.
  ///
  /// In vi, this message translates to:
  /// **'Danh tính, khoá, tin nhắn, file và mọi cài đặt (ngôn ngữ, màu giao diện, biểu tượng, khoá ứng dụng) trên điện thoại này sẽ bị xoá. Haha trở về như mới cài đặt. Không thể hoàn tác.'**
  String get yourIdentityKeysMessagesAndFiles;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get delete;

  /// No description provided for @yesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get yesterday;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @text.
  ///
  /// In vi, this message translates to:
  /// **'{day} tháng {month}'**
  String text(Object day, Object month);

  /// No description provided for @leaveGroup.
  ///
  /// In vi, this message translates to:
  /// **'Rời nhóm \"{name}\"?'**
  String leaveGroup(Object name);

  /// No description provided for @membersWillSeeThatYouLeft.
  ///
  /// In vi, this message translates to:
  /// **'Các thành viên sẽ thấy bạn đã rời nhóm. Tin nhắn của nhóm trên máy này sẽ bị xoá. Muốn vào lại, bạn cần khoá nhóm mới và được chủ nhóm duyệt.'**
  String get membersWillSeeThatYouLeft;

  /// No description provided for @leaveGroup2.
  ///
  /// In vi, this message translates to:
  /// **'Rời nhóm'**
  String get leaveGroup2;

  /// No description provided for @deleteChannel.
  ///
  /// In vi, this message translates to:
  /// **'Xoá kênh \"{name}\"?'**
  String deleteChannel(Object name);

  /// No description provided for @theChannelSPostingKeyIs.
  ///
  /// In vi, this message translates to:
  /// **'Khoá đăng bài của kênh chỉ có trên máy này: sau khi xoá, không ai đăng bài lên kênh được nữa. Các bài đã đăng vẫn công khai trên relay.'**
  String get theChannelSPostingKeyIs;

  /// No description provided for @deleteChannel2.
  ///
  /// In vi, this message translates to:
  /// **'Xoá kênh'**
  String get deleteChannel2;

  /// No description provided for @unfollowChannel.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ theo dõi kênh \"{name}\"?'**
  String unfollowChannel(Object name);

  /// No description provided for @theChannelSPostsWillBe.
  ///
  /// In vi, this message translates to:
  /// **'Bài đăng của kênh sẽ bị xoá khỏi máy này. Bạn có thể theo dõi lại bằng mã kênh.'**
  String get theChannelSPostsWillBe;

  /// No description provided for @unfollow.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ theo dõi'**
  String get unfollow;

  /// No description provided for @couldNotDecryptThisMessage.
  ///
  /// In vi, this message translates to:
  /// **'[Không giải mã được tin nhắn]'**
  String get couldNotDecryptThisMessage;

  /// No description provided for @invalidPublicKey.
  ///
  /// In vi, this message translates to:
  /// **'Khoá công khai không hợp lệ'**
  String get invalidPublicKey;

  /// No description provided for @you.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get you;

  /// No description provided for @originalIcon.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng gốc'**
  String get originalIcon;

  /// No description provided for @looksLikeANotesApp.
  ///
  /// In vi, this message translates to:
  /// **'Trông như ứng dụng ghi chú'**
  String get looksLikeANotesApp;

  /// No description provided for @looksLikeAWeatherApp.
  ///
  /// In vi, this message translates to:
  /// **'Trông như ứng dụng thời tiết'**
  String get looksLikeAWeatherApp;

  /// No description provided for @looksLikeACalendarApp.
  ///
  /// In vi, this message translates to:
  /// **'Trông như ứng dụng lịch'**
  String get looksLikeACalendarApp;

  /// No description provided for @looksLikeAVoiceRecorderApp.
  ///
  /// In vi, this message translates to:
  /// **'Trông như ứng dụng ghi âm'**
  String get looksLikeAVoiceRecorderApp;

  /// No description provided for @youConfirmedTheKey.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xác nhận khoá'**
  String get youConfirmedTheKey;

  /// No description provided for @confirmedYourKey.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận khoá của bạn'**
  String get confirmedYourKey;

  /// No description provided for @youSentAFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi lời mời kết bạn'**
  String get youSentAFriendRequest;

  /// No description provided for @wantsToBeYourFriend.
  ///
  /// In vi, this message translates to:
  /// **'Muốn kết bạn với bạn'**
  String get wantsToBeYourFriend;

  /// No description provided for @youAcceptedTheFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đồng ý kết bạn'**
  String get youAcceptedTheFriendRequest;

  /// No description provided for @acceptedTheFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng ý kết bạn'**
  String get acceptedTheFriendRequest;

  /// No description provided for @youDeclinedTheFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã từ chối lời mời kết bạn'**
  String get youDeclinedTheFriendRequest;

  /// No description provided for @declinedTheFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối lời mời kết bạn'**
  String get declinedTheFriendRequest;

  /// No description provided for @youRemovedThisFriend.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã huỷ kết bạn'**
  String get youRemovedThisFriend;

  /// No description provided for @removedYouAsAFriend.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ kết bạn'**
  String get removedYouAsAFriend;

  /// No description provided for @youWithdrewTheFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã rút lại lời mời kết bạn'**
  String get youWithdrewTheFriendRequest;

  /// No description provided for @withdrewTheFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút lại lời mời kết bạn'**
  String get withdrewTheFriendRequest;

  /// No description provided for @youConfirmedSKey.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xác nhận khoá của {peerName}'**
  String youConfirmedSKey(Object peerName);

  /// No description provided for @confirmedYourKey2.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} đã xác nhận khoá của bạn'**
  String confirmedYourKey2(Object peerName);

  /// No description provided for @youSentAFriendRequestTo.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi lời mời kết bạn tới {peerName}'**
  String youSentAFriendRequestTo(Object peerName);

  /// No description provided for @wantsToBeYourFriend2.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} muốn kết bạn với bạn'**
  String wantsToBeYourFriend2(Object peerName);

  /// No description provided for @youAndAreNowFriendsAnd.
  ///
  /// In vi, this message translates to:
  /// **'Bạn và {peerName} đã là bạn bè, gửi file cho nhau được'**
  String youAndAreNowFriendsAnd(Object peerName);

  /// No description provided for @acceptedYourFriendRequestYouCan.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} đã đồng ý kết bạn, hai bạn gửi file cho nhau được'**
  String acceptedYourFriendRequestYouCan(Object peerName);

  /// No description provided for @youDeclinedSFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã từ chối lời mời kết bạn của {peerName}'**
  String youDeclinedSFriendRequest(Object peerName);

  /// No description provided for @declinedTheFriendRequest2.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} đã từ chối lời mời kết bạn'**
  String declinedTheFriendRequest2(Object peerName);

  /// No description provided for @youRemovedAsAFriend.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã huỷ kết bạn với {peerName}'**
  String youRemovedAsAFriend(Object peerName);

  /// No description provided for @removedYouAsAFriend2.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} đã huỷ kết bạn'**
  String removedYouAsAFriend2(Object peerName);

  /// No description provided for @withdrewTheFriendRequest2.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} đã rút lại lời mời kết bạn'**
  String withdrewTheFriendRequest2(Object peerName);

  /// No description provided for @fileTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'File quá lớn so với bộ nhớ còn trống.'**
  String get fileTooLarge;

  /// No description provided for @invalidFileInformation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin file không hợp lệ'**
  String get invalidFileInformation;

  /// No description provided for @couldNotConnectToThisRelay.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được tới relay này (sai địa chỉ, relay đang tắt hoặc mạng chặn). Haha chỉ thêm relay đã kết nối thử thành công.'**
  String get couldNotConnectToThisRelay;

  /// No description provided for @thisPhoneCannotChangeTheIcon.
  ///
  /// In vi, this message translates to:
  /// **'Máy này không đổi được biểu tượng.'**
  String get thisPhoneCannotChangeTheIcon;

  /// No description provided for @publicKeyCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép khoá công khai'**
  String get publicKeyCopied;

  /// No description provided for @account.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get account;

  /// No description provided for @anonymousNoSignUp.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn danh · không cần đăng ký'**
  String get anonymousNoSignUp;

  /// No description provided for @nickname.
  ///
  /// In vi, this message translates to:
  /// **'BIỆT DANH'**
  String get nickname;

  /// No description provided for @changeNickname.
  ///
  /// In vi, this message translates to:
  /// **'Đổi biệt danh'**
  String get changeNickname;

  /// No description provided for @yourNicknameIsShownToOthers.
  ///
  /// In vi, this message translates to:
  /// **'Biệt danh hiển thị với người khác. Bạn có thể đổi bất cứ lúc nào.'**
  String get yourNicknameIsShownToOthers;

  /// No description provided for @publicKey.
  ///
  /// In vi, this message translates to:
  /// **'KHOÁ CÔNG KHAI'**
  String get publicKey;

  /// No description provided for @publicKey2.
  ///
  /// In vi, this message translates to:
  /// **'Khoá công khai {npub}'**
  String publicKey2(Object npub);

  /// No description provided for @copyPublicKey.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép khoá công khai'**
  String get copyPublicKey;

  /// No description provided for @thisKeyIsYourIdentityNo.
  ///
  /// In vi, this message translates to:
  /// **'Khoá này là danh tính của bạn, không cần tài khoản. Gửi nó cho bạn bè để họ nhắn tin cho bạn.'**
  String get thisKeyIsYourIdentityNo;

  /// No description provided for @myQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR của tôi'**
  String get myQrCode;

  /// No description provided for @scanQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR'**
  String get scanQrCode;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @comingSoon.
  ///
  /// In vi, this message translates to:
  /// **'Sắp có'**
  String get comingSoon;

  /// No description provided for @leaveEmptyToUseTheDefault.
  ///
  /// In vi, this message translates to:
  /// **'Để trống để dùng tên mặc định {defaultName}.'**
  String leaveEmptyToUseTheDefault(Object defaultName);

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @couldNotLoadTheChatList.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách đoạn chat.'**
  String get couldNotLoadTheChatList;

  /// No description provided for @noChatsFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy đoạn chat nào.'**
  String get noChatsFound;

  /// No description provided for @chats.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn chat'**
  String get chats;

  /// No description provided for @connecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối…'**
  String get connecting;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tìm kiếm'**
  String get clearSearch;

  /// No description provided for @newText.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get newText;

  /// No description provided for @noChatsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đoạn chat nào'**
  String get noChatsYet;

  /// No description provided for @pasteThePublicKeyNpubOf.
  ///
  /// In vi, this message translates to:
  /// **'Dán khoá công khai (npub) của người bạn muốn nhắn để bắt đầu một đoạn chat riêng tư.'**
  String get pasteThePublicKeyNpubOf;

  /// No description provided for @startANewChat.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu đoạn chat mới'**
  String get startANewChat;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @newMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn mới'**
  String get newMessage;

  /// No description provided for @pasteTheOtherPersonSPublic.
  ///
  /// In vi, this message translates to:
  /// **'Dán khoá công khai (npub) của người kia'**
  String get pasteTheOtherPersonSPublic;

  /// No description provided for @newGroup.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm mới'**
  String get newGroup;

  /// No description provided for @nameTheGroupAndAddMembers.
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên nhóm và thêm thành viên'**
  String get nameTheGroupAndAddMembers;

  /// No description provided for @joinWithAGroupKey.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia bằng khoá nhóm'**
  String get joinWithAGroupKey;

  /// No description provided for @enterTheKeyOrScanThe.
  ///
  /// In vi, this message translates to:
  /// **'Nhập khoá hoặc quét mã QR khoá nhóm'**
  String get enterTheKeyOrScanThe;

  /// No description provided for @newChannel.
  ///
  /// In vi, this message translates to:
  /// **'Kênh mới'**
  String get newChannel;

  /// No description provided for @createYourOwnChannel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo kênh của bạn'**
  String get createYourOwnChannel;

  /// No description provided for @followAChannel.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi kênh'**
  String get followAChannel;

  /// No description provided for @scanAChannelQrCodeTo.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR kênh để luôn nhận tin mới'**
  String get scanAChannelQrCodeTo;

  /// No description provided for @pasteThePublicKeyOfThe.
  ///
  /// In vi, this message translates to:
  /// **'Hãy dán khoá công khai của người bạn muốn nhắn.'**
  String get pasteThePublicKeyOfThe;

  /// No description provided for @invalidPublicKeyCheckTheNpub.
  ///
  /// In vi, this message translates to:
  /// **'Khoá công khai không hợp lệ. Hãy kiểm tra lại npub bạn được gửi.'**
  String get invalidPublicKeyCheckTheNpub;

  /// No description provided for @thisIsYourOwnPublicKey.
  ///
  /// In vi, this message translates to:
  /// **'Đây là khoá công khai của chính bạn.'**
  String get thisIsYourOwnPublicKey;

  /// No description provided for @theClipboardIsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bộ nhớ tạm đang trống.'**
  String get theClipboardIsEmpty;

  /// No description provided for @couldNotCreateTheChatPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được đoạn chat. Vui lòng thử lại.'**
  String get couldNotCreateTheChatPlease;

  /// No description provided for @startChatting.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu trò chuyện'**
  String get startChatting;

  /// No description provided for @publicKey3.
  ///
  /// In vi, this message translates to:
  /// **'Khoá công khai'**
  String get publicKey3;

  /// No description provided for @pasteThePublicKeyNpubThe.
  ///
  /// In vi, this message translates to:
  /// **'Dán khoá công khai (npub) mà người kia gửi cho bạn. Cũng nhận nprofile, liên kết nostr: hoặc khoá hex.'**
  String get pasteThePublicKeyNpubThe;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In vi, this message translates to:
  /// **'Dán từ bộ nhớ tạm'**
  String get pasteFromClipboard;

  /// No description provided for @nicknameOptional.
  ///
  /// In vi, this message translates to:
  /// **'Tên gợi nhớ (tuỳ chọn)'**
  String get nicknameOptional;

  /// No description provided for @onlySavedOnThisPhoneThe.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ lưu trên điện thoại này, người kia không thấy.'**
  String get onlySavedOnThisPhoneThe;

  /// No description provided for @paste.
  ///
  /// In vi, this message translates to:
  /// **'Dán'**
  String get paste;

  /// No description provided for @exampleMinh.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Minh'**
  String get exampleMinh;

  /// No description provided for @block.
  ///
  /// In vi, this message translates to:
  /// **'Chặn {displayName}?'**
  String block(Object displayName);

  /// No description provided for @unblock.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn {displayName}?'**
  String unblock(Object displayName);

  /// No description provided for @hahaWillIgnoreEveryMessageFile.
  ///
  /// In vi, this message translates to:
  /// **'Haha sẽ bỏ qua mọi tin nhắn, file và lời mời của người này, kể cả khi bạn xoá đoạn chat. Họ không được báo.'**
  String get hahaWillIgnoreEveryMessageFile;

  /// No description provided for @youWillGetMessagesFilesAnd.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ nhận lại tin nhắn, file và lời mời của người này.'**
  String get youWillGetMessagesFilesAnd;

  /// No description provided for @block2.
  ///
  /// In vi, this message translates to:
  /// **'Chặn'**
  String get block2;

  /// No description provided for @unblock2.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn'**
  String get unblock2;

  /// No description provided for @deleteChat.
  ///
  /// In vi, this message translates to:
  /// **'Xoá đoạn chat?'**
  String get deleteChat;

  /// No description provided for @allMessagesWithWillBeDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ tin nhắn với {displayName} sẽ bị xoá khỏi điện thoại này. Không thể hoàn tác.'**
  String allMessagesWithWillBeDeleted(Object displayName);

  /// No description provided for @thatDidNotWorkPleaseTry.
  ///
  /// In vi, this message translates to:
  /// **'Không thực hiện được. Vui lòng thử lại.'**
  String get thatDidNotWorkPleaseTry;

  /// No description provided for @deleteChannelFromPhone.
  ///
  /// In vi, this message translates to:
  /// **'Xoá kênh khỏi máy'**
  String get deleteChannelFromPhone;

  /// No description provided for @unfollowChannel2.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ theo dõi kênh'**
  String get unfollowChannel2;

  /// No description provided for @deleteChat2.
  ///
  /// In vi, this message translates to:
  /// **'Xoá đoạn chat'**
  String get deleteChat2;

  /// No description provided for @removeFromFavorites.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi yêu thích'**
  String get removeFromFavorites;

  /// No description provided for @addToFavorites.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào yêu thích'**
  String get addToFavorites;

  /// No description provided for @blocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã chặn'**
  String get blocked;

  /// No description provided for @noMessagesYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn'**
  String get noMessagesYet;

  /// No description provided for @unreadMessages.
  ///
  /// In vi, this message translates to:
  /// **'{count} tin nhắn chưa đọc'**
  String unreadMessages(int count);

  /// No description provided for @comingSoon2.
  ///
  /// In vi, this message translates to:
  /// **'{title}, sắp có'**
  String comingSoon2(Object title);

  /// No description provided for @sending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi'**
  String get sending;

  /// No description provided for @sent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi'**
  String get sent;

  /// No description provided for @sendingFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi không thành công'**
  String get sendingFailed;

  /// No description provided for @favorite.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thích'**
  String get favorite;

  /// No description provided for @block3.
  ///
  /// In vi, this message translates to:
  /// **'Chặn {name}?'**
  String block3(Object name);

  /// No description provided for @unblock3.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn {name}?'**
  String unblock3(Object name);

  /// No description provided for @youWillNoLongerGetMessages.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ không nhận tin nhắn từ người này nữa. Người này không được thông báo.'**
  String get youWillNoLongerGetMessages;

  /// No description provided for @youWillGetMessagesFromThis.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ nhận lại tin nhắn từ người này.'**
  String get youWillGetMessagesFromThis;

  /// No description provided for @removeAsAFriend.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ kết bạn với {name}?'**
  String removeAsAFriend(Object name);

  /// No description provided for @youWillNoLongerBeAble.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn sẽ không gửi file cho nhau được nữa (vẫn nhắn tin được). {name} sẽ được báo.'**
  String youWillNoLongerBeAble(Object name);

  /// No description provided for @removeFriend.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ kết bạn'**
  String get removeFriend;

  /// No description provided for @allMessagesWithWillBeDeleted2.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ tin nhắn với {displayName} sẽ bị xoá khỏi điện thoại này. {b}Không thể hoàn tác.'**
  String allMessagesWithWillBeDeleted2(Object displayName, Object b);

  /// No description provided for @couldNotDeleteTheChatPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không xoá được đoạn chat. Vui lòng thử lại.'**
  String get couldNotDeleteTheChatPlease;

  /// No description provided for @addFriend.
  ///
  /// In vi, this message translates to:
  /// **'Kết bạn'**
  String get addFriend;

  /// No description provided for @onlyFriendsCanSendEachOther.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bạn bè mới gửi file cho nhau được. {name} cần đồng ý.'**
  String onlyFriendsCanSendEachOther(Object name);

  /// No description provided for @friendRequestSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lời mời kết bạn'**
  String get friendRequestSent;

  /// No description provided for @waitingForToAccept.
  ///
  /// In vi, this message translates to:
  /// **'Chờ {name} đồng ý'**
  String waitingForToAccept(Object name);

  /// No description provided for @withdrawRequest.
  ///
  /// In vi, this message translates to:
  /// **'Rút lại lời mời'**
  String get withdrawRequest;

  /// No description provided for @acceptFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý kết bạn'**
  String get acceptFriendRequest;

  /// No description provided for @wantsToBeFriendsToSend.
  ///
  /// In vi, this message translates to:
  /// **'{name} muốn kết bạn để gửi file cho nhau'**
  String wantsToBeFriendsToSend(Object name);

  /// No description provided for @decline.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get decline;

  /// No description provided for @friends.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè'**
  String get friends;

  /// No description provided for @youCanSendFilesStraightTo.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn gửi file thẳng cho nhau được'**
  String get youCanSendFilesStraightTo;

  /// No description provided for @contactNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy người liên hệ.'**
  String get contactNotFound;

  /// No description provided for @safetyNumber.
  ///
  /// In vi, this message translates to:
  /// **'MÃ AN TOÀN'**
  String get safetyNumber;

  /// No description provided for @verified.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh'**
  String get verified;

  /// No description provided for @turnOnWhenThisNumberMatches.
  ///
  /// In vi, this message translates to:
  /// **'Bật khi mã này trùng với mã trên máy của {name}. Người đó sẽ được báo.'**
  String turnOnWhenThisNumberMatches(Object name);

  /// No description provided for @friends2.
  ///
  /// In vi, this message translates to:
  /// **'BẠN BÈ'**
  String get friends2;

  /// No description provided for @rename.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên'**
  String get rename;

  /// No description provided for @unblock4.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn {name}'**
  String unblock4(Object name);

  /// No description provided for @block4.
  ///
  /// In vi, this message translates to:
  /// **'Chặn {name}'**
  String block4(Object name);

  /// No description provided for @copied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get copied;

  /// No description provided for @notVerified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh'**
  String get notVerified;

  /// No description provided for @thisNameIsOnlySavedOn.
  ///
  /// In vi, this message translates to:
  /// **'Tên này chỉ lưu trên điện thoại của bạn.'**
  String get thisNameIsOnlySavedOn;

  /// No description provided for @couldNotSendTheMessagePlease.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được tin nhắn. Vui lòng thử lại.'**
  String get couldNotSendTheMessagePlease;

  /// No description provided for @couldNotResendPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi lại được. Vui lòng thử lại.'**
  String get couldNotResendPleaseTryAgain;

  /// No description provided for @messageCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép tin nhắn'**
  String get messageCopied;

  /// No description provided for @couldNotSendTheFilePlease.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được file. Vui lòng thử lại.'**
  String get couldNotSendTheFilePlease;

  /// No description provided for @couldNotSendTryAgainLater.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được. Thử lại sau.'**
  String get couldNotSendTryAgainLater;

  /// No description provided for @savedTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào {location}'**
  String savedTo(Object location);

  /// No description provided for @couldNotSaveTheFileTry.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được file. Thử lại sau.'**
  String get couldNotSaveTheFileTry;

  /// No description provided for @couldNotReceiveItAgainTry.
  ///
  /// In vi, this message translates to:
  /// **'Không nhận lại được. Thử lại sau.'**
  String get couldNotReceiveItAgainTry;

  /// No description provided for @sendDirectlyWhileTorIsOn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thẳng khi Tor đang bật?'**
  String get sendDirectlyWhileTorIsOn;

  /// No description provided for @receiveDirectlyWhileTorIsOn.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thẳng khi Tor đang bật?'**
  String get receiveDirectlyWhileTorIsOn;

  /// No description provided for @messagesStillGoThroughTorBut.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn vẫn đi qua Tor, nhưng file đi thẳng giữa hai máy nên máy bên kia sẽ thấy địa chỉ IP của bạn. Nội dung file vẫn được mã hoá đầu cuối.'**
  String get messagesStillGoThroughTorBut;

  /// No description provided for @sendDirectlyAnyway.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn gửi thẳng'**
  String get sendDirectlyAnyway;

  /// No description provided for @receiveDirectlyAnyway.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn nhận thẳng'**
  String get receiveDirectlyAnyway;

  /// No description provided for @couldNotConnectDirectlyTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không nối thẳng được. Thử lại sau.'**
  String get couldNotConnectDirectlyTryAgain;

  /// No description provided for @couldNotCancelPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không huỷ được. Vui lòng thử lại.'**
  String get couldNotCancelPleaseTryAgain;

  /// No description provided for @resend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại'**
  String get resend;

  /// No description provided for @copy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get copy;

  /// No description provided for @cancelSending.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ gửi'**
  String get cancelSending;

  /// No description provided for @couldNotUnblockPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không bỏ chặn được. Vui lòng thử lại.'**
  String get couldNotUnblockPleaseTryAgain;

  /// No description provided for @privateMessagesAreEndToEnd.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn riêng được mã hoá đầu cuối'**
  String get privateMessagesAreEndToEnd;

  /// No description provided for @sProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của {name}'**
  String sProfile(Object name);

  /// No description provided for @contactInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin người liên hệ'**
  String get contactInfo;

  /// No description provided for @privateGroupMembers.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm riêng tư · {membersLength} thành viên'**
  String privateGroupMembers(int membersLength);

  /// No description provided for @publicChannelYouAreTheOwner.
  ///
  /// In vi, this message translates to:
  /// **'Kênh công khai · bạn là chủ kênh'**
  String get publicChannelYouAreTheOwner;

  /// No description provided for @publicChannel.
  ///
  /// In vi, this message translates to:
  /// **'Kênh công khai'**
  String get publicChannel;

  /// No description provided for @groupKey.
  ///
  /// In vi, this message translates to:
  /// **'Khoá nhóm'**
  String get groupKey;

  /// No description provided for @channelQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR kênh'**
  String get channelQrCode;

  /// No description provided for @qrCodeAndKeyToInvite.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR và khoá để mời người khác'**
  String get qrCodeAndKeyToInvite;

  /// No description provided for @soOthersCanFollowTheChannel.
  ///
  /// In vi, this message translates to:
  /// **'Để người khác theo dõi kênh'**
  String get soOthersCanFollowTheChannel;

  /// No description provided for @addMembers.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thành viên'**
  String get addMembers;

  /// No description provided for @members.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên · {membersLength}'**
  String members(Object membersLength);

  /// No description provided for @groupCreator.
  ///
  /// In vi, this message translates to:
  /// **'Người tạo nhóm'**
  String get groupCreator;

  /// No description provided for @couldNotSendPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được. Vui lòng thử lại.'**
  String get couldNotSendPleaseTryAgain;

  /// No description provided for @couldNotLeaveTheGroupPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không rời nhóm được. Vui lòng thử lại.'**
  String get couldNotLeaveTheGroupPlease;

  /// No description provided for @message.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin...'**
  String get message;

  /// No description provided for @postToTheChannel.
  ///
  /// In vi, this message translates to:
  /// **'Đăng bài lên kênh...'**
  String get postToTheChannel;

  /// No description provided for @notSentTapToResend.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được · Chạm để gửi lại'**
  String get notSentTapToResend;

  /// No description provided for @groupMembers.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm · {membersLength} thành viên'**
  String groupMembers(int membersLength);

  /// No description provided for @publicChannelOnlyYouPost.
  ///
  /// In vi, this message translates to:
  /// **'Kênh công khai · chỉ bạn đăng bài'**
  String get publicChannelOnlyYouPost;

  /// No description provided for @groupInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin nhóm'**
  String get groupInfo;

  /// No description provided for @channelInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin kênh'**
  String get channelInfo;

  /// No description provided for @members2.
  ///
  /// In vi, this message translates to:
  /// **'{membersLength} thành viên'**
  String members2(int membersLength);

  /// No description provided for @thisGroupOrChannelIsNo.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm hoặc kênh này không còn trên máy.'**
  String get thisGroupOrChannelIsNo;

  /// No description provided for @sendFile.
  ///
  /// In vi, this message translates to:
  /// **'Gửi file'**
  String get sendFile;

  /// No description provided for @send.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get send;

  /// No description provided for @youBlockedThisPerson.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã chặn người này'**
  String get youBlockedThisPerson;

  /// No description provided for @file.
  ///
  /// In vi, this message translates to:
  /// **'File {fileName}, {size}{status}'**
  String file(Object fileName, Object size, Object status);

  /// No description provided for @saveFileToPhone.
  ///
  /// In vi, this message translates to:
  /// **'Lưu file về máy'**
  String get saveFileToPhone;

  /// No description provided for @receiveAgain.
  ///
  /// In vi, this message translates to:
  /// **'Nhận lại'**
  String get receiveAgain;

  /// No description provided for @pictureTapToViewFullScreen.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {fileName}. Chạm để xem toàn màn hình'**
  String pictureTapToViewFullScreen(Object fileName);

  /// No description provided for @cannotShowThisPicture.
  ///
  /// In vi, this message translates to:
  /// **'Không hiện được ảnh này.'**
  String get cannotShowThisPicture;

  /// No description provided for @encrypting.
  ///
  /// In vi, this message translates to:
  /// **'Đang mã hoá {f}'**
  String encrypting(Object f);

  /// No description provided for @encrypting2.
  ///
  /// In vi, this message translates to:
  /// **'Đang mã hoá'**
  String get encrypting2;

  /// No description provided for @connectingDirectly.
  ///
  /// In vi, this message translates to:
  /// **'Đang nối thẳng'**
  String get connectingDirectly;

  /// No description provided for @sendingDirectly.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi thẳng {f}'**
  String sendingDirectly(Object f);

  /// No description provided for @receiving.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận {f}'**
  String receiving(Object f);

  /// No description provided for @checking.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra'**
  String get checking;

  /// No description provided for @saving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu {f}'**
  String saving(Object f);

  /// No description provided for @torIsOnSendingDirectlyLets.
  ///
  /// In vi, this message translates to:
  /// **'Tor đang bật: gửi thẳng sẽ cho máy người nhận thấy địa chỉ IP của bạn'**
  String get torIsOnSendingDirectlyLets;

  /// No description provided for @torIsOnReceivingDirectlyLets.
  ///
  /// In vi, this message translates to:
  /// **'Tor đang bật: nhận thẳng sẽ cho máy người gửi thấy địa chỉ IP của bạn'**
  String get torIsOnReceivingDirectlyLets;

  /// No description provided for @noDirectConnectionYetHahaWill.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nối thẳng được, Haha sẽ thử lại'**
  String get noDirectConnectionYetHahaWill;

  /// No description provided for @interruptedHahaWillContinueSending.
  ///
  /// In vi, this message translates to:
  /// **'Bị ngắt giữa chừng, Haha sẽ gửi tiếp'**
  String get interruptedHahaWillContinueSending;

  /// No description provided for @waitingToSend.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ gửi'**
  String get waitingToSend;

  /// No description provided for @notSentYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được'**
  String get notSentYet;

  /// No description provided for @waitingForTheReceiverToOpen.
  ///
  /// In vi, this message translates to:
  /// **'Chờ người nhận mở Haha'**
  String get waitingForTheReceiverToOpen;

  /// No description provided for @deliveredToTheReceiverSPhone.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi tới máy người nhận'**
  String get deliveredToTheReceiverSPhone;

  /// No description provided for @waitingForTheSenderSPhone.
  ///
  /// In vi, this message translates to:
  /// **'Chờ máy người gửi mở Haha'**
  String get waitingForTheSenderSPhone;

  /// No description provided for @receivingFailed.
  ///
  /// In vi, this message translates to:
  /// **'Nhận không thành công'**
  String get receivingFailed;

  /// No description provided for @filesAreOnlyReceivedFromFriends.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhận file từ bạn bè'**
  String get filesAreOnlyReceivedFromFriends;

  /// No description provided for @theFileHasExpired.
  ///
  /// In vi, this message translates to:
  /// **'File đã hết hạn'**
  String get theFileHasExpired;

  /// No description provided for @theFileIsDamagedOrWas.
  ///
  /// In vi, this message translates to:
  /// **'File bị lỗi hoặc đã bị thay đổi'**
  String get theFileIsDamagedOrWas;

  /// No description provided for @hahaCannotOpenThisFile.
  ///
  /// In vi, this message translates to:
  /// **'Haha không mở được file này'**
  String get hahaCannotOpenThisFile;

  /// No description provided for @expiresAt.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn lúc {when}'**
  String expiresAt(Object when);

  /// No description provided for @expiredAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn lúc {when}'**
  String expiredAt(Object when);

  /// No description provided for @theFileIsRenamedToThe.
  ///
  /// In vi, this message translates to:
  /// **'Tên file được đổi theo giờ chọn. File được mã hoá trên máy rồi đi thẳng sang máy người nhận khi hai bạn cùng mở Haha (kể cả chạy nền), không qua máy chủ nào. Máy giữ file chờ gửi tối đa 72 giờ.'**
  String get theFileIsRenamedToThe;

  /// No description provided for @fileTooLarge2.
  ///
  /// In vi, this message translates to:
  /// **'File quá lớn'**
  String get fileTooLarge2;

  /// No description provided for @thisFileIsTooLargeTo.
  ///
  /// In vi, this message translates to:
  /// **'File quá lớn so với bộ nhớ còn trống.'**
  String get thisFileIsTooLargeTo;

  /// No description provided for @wantsToBeFriendsToSend2.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} muốn kết bạn để gửi file cho nhau'**
  String wantsToBeFriendsToSend2(Object peerName);

  /// No description provided for @accept.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get accept;

  /// No description provided for @onlyFriendsCanSendEachOther2.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bạn bè mới gửi file cho nhau được. Gửi lời mời kết bạn tới {peerName}? Khi {peerName2} đồng ý, hai bạn gửi file thẳng cho nhau được.'**
  String onlyFriendsCanSendEachOther2(Object peerName, Object peerName2);

  /// No description provided for @sendFriendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lời mời kết bạn'**
  String get sendFriendRequest;

  /// No description provided for @sentYouAFriendRequestAccept.
  ///
  /// In vi, this message translates to:
  /// **'{peerName} đã mời bạn kết bạn. Đồng ý để hai bạn gửi file thẳng cho nhau.'**
  String sentYouAFriendRequestAccept(Object peerName);

  /// No description provided for @youSentAFriendRequestWhen.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi lời mời kết bạn. Khi {peerName} đồng ý, hai bạn gửi file cho nhau được.'**
  String youSentAFriendRequestWhen(Object peerName);

  /// No description provided for @filesGoToFriendsOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ gửi file cho bạn bè'**
  String get filesGoToFriendsOnly;

  /// No description provided for @tapToResend.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để gửi lại'**
  String get tapToResend;

  /// No description provided for @openSettingsAppsHaha.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt > Ứng dụng > Haha.'**
  String get openSettingsAppsHaha;

  /// No description provided for @chooseBatteryOrBatterySaver.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Pin (hoặc Tiết kiệm pin).'**
  String get chooseBatteryOrBatterySaver;

  /// No description provided for @chooseUnrestricted.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Không hạn chế.'**
  String get chooseUnrestricted;

  /// No description provided for @turnOnAutoStartIfYour.
  ///
  /// In vi, this message translates to:
  /// **'Bật Tự khởi chạy nếu máy có mục này.'**
  String get turnOnAutoStartIfYour;

  /// No description provided for @guide.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn'**
  String get guide;

  /// No description provided for @turnOffBatteryOptimization.
  ///
  /// In vi, this message translates to:
  /// **'Tắt tối ưu hoá pin'**
  String get turnOffBatteryOptimization;

  /// No description provided for @somePhonesXiaomiOppoSamsungStill.
  ///
  /// In vi, this message translates to:
  /// **'Một số máy (Xiaomi, OPPO, Samsung…) vẫn tắt Haha khi chạy nền. Làm theo các bước sau:'**
  String get somePhonesXiaomiOppoSamsungStill;

  /// No description provided for @openBatterySettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt pin'**
  String get openBatterySettings;

  /// No description provided for @done.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get done;

  /// No description provided for @permissionCheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra quyền'**
  String get permissionCheck;

  /// No description provided for @hahaSPermissions.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của Haha'**
  String get hahaSPermissions;

  /// No description provided for @turnHahaSPermissionsBackOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật lại quyền cho Haha'**
  String get turnHahaSPermissionsBackOn;

  /// No description provided for @everyPermissionHahaNeedsIsOn.
  ///
  /// In vi, this message translates to:
  /// **'Mọi quyền Haha cần đều đang bật. Tin nhắn sẽ đến ngay cả khi bạn đóng ứng dụng.'**
  String get everyPermissionHahaNeedsIsOn;

  /// No description provided for @hahaChecksItsPermissionsAtEvery.
  ///
  /// In vi, this message translates to:
  /// **'Haha kiểm tra quyền mỗi lần mở. Có quyền đã bị tắt nên tin nhắn có thể đến chậm.'**
  String get hahaChecksItsPermissionsAtEvery;

  /// No description provided for @internetConnection.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Internet'**
  String get internetConnection;

  /// No description provided for @notifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifications;

  /// No description provided for @background.
  ///
  /// In vi, this message translates to:
  /// **'Chạy nền'**
  String get background;

  /// No description provided for @turnPermissionsBackOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật lại quyền'**
  String get turnPermissionsBackOn;

  /// No description provided for @later.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get later;

  /// No description provided for @couldNotFinishPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể hoàn tất. Vui lòng thử lại.'**
  String get couldNotFinishPleaseTryAgain;

  /// No description provided for @step13.
  ///
  /// In vi, this message translates to:
  /// **'Bước 1/3'**
  String get step13;

  /// No description provided for @wiFiAndMobileData.
  ///
  /// In vi, this message translates to:
  /// **'Wi‑Fi và mạng di động'**
  String get wiFiAndMobileData;

  /// No description provided for @hahaSendsAndReceivesMessagesThrough.
  ///
  /// In vi, this message translates to:
  /// **'Haha gửi và nhận tin nhắn qua các relay Nostr trên Internet, nên cần dùng Wi‑Fi hoặc mạng di động.'**
  String get hahaSendsAndReceivesMessagesThrough;

  /// No description provided for @connectingToTheTorNetworkThe.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối mạng Tor… Lần đầu có thể mất vài phút.'**
  String get connectingToTheTorNetworkThe;

  /// No description provided for @couldNotConnectToTheTor.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được mạng Tor. Mạng bạn đang dùng có thể chặn Tor: hãy thử lại, hoặc tắt Tor để kết nối thẳng.'**
  String get couldNotConnectToTheTor;

  /// No description provided for @noInternetConnectionYetTurnOn.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được Internet. Hãy bật Wi‑Fi hoặc dữ liệu di động rồi thử lại.'**
  String get noInternetConnectionYetTurnOn;

  /// No description provided for @tryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get tryAgain;

  /// No description provided for @allowConnection.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép kết nối'**
  String get allowConnection;

  /// No description provided for @step23.
  ///
  /// In vi, this message translates to:
  /// **'Bước 2/3'**
  String get step23;

  /// No description provided for @getMessageNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông báo tin nhắn'**
  String get getMessageNotifications;

  /// No description provided for @letHahaTellYouAboutNew.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép Haha báo cho bạn khi có tin nhắn mới, kể cả khi bạn không mở ứng dụng.'**
  String get letHahaTellYouAboutNew;

  /// No description provided for @notificationsAreOn.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật thông báo.'**
  String get notificationsAreOn;

  /// No description provided for @notificationsAreNotOnYouCan.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo chưa được bật. Bạn có thể thử lại, hoặc bật sau trong Cài đặt.'**
  String get notificationsAreNotOnYouCan;

  /// No description provided for @continueText.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get continueText;

  /// No description provided for @allowNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép thông báo'**
  String get allowNotifications;

  /// No description provided for @step33.
  ///
  /// In vi, this message translates to:
  /// **'Bước 3/3'**
  String get step33;

  /// No description provided for @allowRunningInTheBackground.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép chạy nền'**
  String get allowRunningInTheBackground;

  /// No description provided for @keepsTheRelayConnectionWhenYou.
  ///
  /// In vi, this message translates to:
  /// **'Giữ kết nối với relay khi bạn thoát ứng dụng, để tin nhắn đến đúng lúc.'**
  String get keepsTheRelayConnectionWhenYou;

  /// No description provided for @seeHowToTurnOffBattery.
  ///
  /// In vi, this message translates to:
  /// **'Xem hướng dẫn tắt tối ưu pin'**
  String get seeHowToTurnOffBattery;

  /// No description provided for @hahaMayRunInTheBackground.
  ///
  /// In vi, this message translates to:
  /// **'Haha đã được phép chạy nền.'**
  String get hahaMayRunInTheBackground;

  /// No description provided for @hahaMayNotRunInThe.
  ///
  /// In vi, this message translates to:
  /// **'Haha chưa được phép chạy nền nên tin nhắn có thể đến chậm khi bạn thoát ứng dụng.'**
  String get hahaMayNotRunInThe;

  /// No description provided for @finish.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get finish;

  /// No description provided for @privateAnonymousMessagingNoSignUp.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng nhắn tin riêng tư, ẩn danh.\nKhông cần đăng ký, không cần số điện thoại.'**
  String get privateAnonymousMessagingNoSignUp;

  /// No description provided for @fast.
  ///
  /// In vi, this message translates to:
  /// **'Nhanh chóng'**
  String get fast;

  /// No description provided for @messagesArriveInstantlyThroughTheWorldwide.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn đến tức thì qua mạng lưới relay\nNostr khắp thế giới, không có máy chủ trung tâm.'**
  String get messagesArriveInstantlyThroughTheWorldwide;

  /// No description provided for @n1Second.
  ///
  /// In vi, this message translates to:
  /// **'< 1 giây'**
  String get n1Second;

  /// No description provided for @free.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get free;

  /// No description provided for @noAdsNoFeesHahaIs.
  ///
  /// In vi, this message translates to:
  /// **'Không quảng cáo, không trả phí.\nHaha miễn phí cho tất cả mọi người.'**
  String get noAdsNoFeesHahaIs;

  /// No description provided for @n0.
  ///
  /// In vi, this message translates to:
  /// **'0đ'**
  String get n0;

  /// No description provided for @secure.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật'**
  String get secure;

  /// No description provided for @noPhoneNumberNoEmailOnly.
  ///
  /// In vi, this message translates to:
  /// **'Không số điện thoại, không email. Chỉ bạn\nvà người nhận đọc được tin nhắn.'**
  String get noPhoneNumberNoEmailOnly;

  /// No description provided for @switchToLightTheme.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang giao diện sáng'**
  String get switchToLightTheme;

  /// No description provided for @switchToDarkTheme.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang giao diện tối'**
  String get switchToDarkTheme;

  /// No description provided for @startMessaging.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu nhắn tin'**
  String get startMessaging;

  /// No description provided for @connectThroughTheTorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối qua mạng Tor'**
  String get connectThroughTheTorNetwork;

  /// No description provided for @onlyMessagesGoThroughTorHides.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tin nhắn đi qua Tor (ẩn IP, chậm hơn). Gửi file thẳng thì hỏi trước.'**
  String get onlyMessagesGoThroughTorHides;

  /// No description provided for @messageMeOnHahaOpenHaha.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin với mình trên Haha: mở Haha, chọn Quét mã QR và quét mã này.\nKhoá công khai của mình: {npub}'**
  String messageMeOnHahaOpenHaha(Object npub);

  /// No description provided for @couldNotOpenTheShareSheet.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bảng chia sẻ. Vui lòng thử lại.'**
  String get couldNotOpenTheShareSheet;

  /// No description provided for @pictureSavedTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ảnh vào {location}'**
  String pictureSavedTo(Object location);

  /// No description provided for @notEnoughFreeSpaceToSave.
  ///
  /// In vi, this message translates to:
  /// **'Không đủ chỗ trống để lưu ảnh.'**
  String get notEnoughFreeSpaceToSave;

  /// No description provided for @couldNotSaveThePicturePlease.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được ảnh. Vui lòng thử lại.'**
  String get couldNotSaveThePicturePlease;

  /// No description provided for @scanThisCodeToMessageYou.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã để nhắn tin với bạn'**
  String get scanThisCodeToMessageYou;

  /// No description provided for @yourQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR của bạn'**
  String get yourQrCode;

  /// No description provided for @share.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get share;

  /// No description provided for @savePicture.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh'**
  String get savePicture;

  /// No description provided for @thisIsYourOwnQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Đây là mã QR của chính bạn.'**
  String get thisIsYourOwnQrCode;

  /// No description provided for @thisIsNotAHahaQr.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải mã QR của Haha.'**
  String get thisIsNotAHahaQr;

  /// No description provided for @myCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã của tôi'**
  String get myCode;

  /// No description provided for @scanCode.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã'**
  String get scanCode;

  /// No description provided for @cannotReadThisPictureChooseAnother.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được ảnh này. Hãy chọn ảnh khác.'**
  String get cannotReadThisPictureChooseAnother;

  /// No description provided for @noQrCodeFoundInThis.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy mã QR trong ảnh này.'**
  String get noQrCodeFoundInThis;

  /// No description provided for @theQrCodeOnlyHoldsYour.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR chỉ chứa khoá công khai của bạn, không có tin nhắn hay dữ liệu cá nhân.'**
  String get theQrCodeOnlyHoldsYour;

  /// No description provided for @cannotOpenTheCameraYouCan.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera. Bạn vẫn có thể chọn ảnh mã QR từ thư viện.'**
  String get cannotOpenTheCameraYouCan;

  /// No description provided for @hahaNeedsTheCameraToScan.
  ///
  /// In vi, this message translates to:
  /// **'Haha cần quyền dùng camera để quét mã QR. Ảnh từ camera chỉ được đọc trên máy này.'**
  String get hahaNeedsTheCameraToScan;

  /// No description provided for @allowCamera.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép camera'**
  String get allowCamera;

  /// No description provided for @theCameraPermissionIsOffTurn.
  ///
  /// In vi, this message translates to:
  /// **'Quyền camera đang bị tắt. Hãy bật Camera cho Haha trong Cài đặt.'**
  String get theCameraPermissionIsOffTurn;

  /// No description provided for @openSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt'**
  String get openSettings;

  /// No description provided for @putTheOtherPersonSQr.
  ///
  /// In vi, this message translates to:
  /// **'Đưa mã QR của người kia vào khung'**
  String get putTheOtherPersonSQr;

  /// No description provided for @pickAQrCodePictureFrom.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh mã QR từ thư viện'**
  String get pickAQrCodePictureFrom;

  /// No description provided for @openChat.
  ///
  /// In vi, this message translates to:
  /// **'Mở đoạn chat'**
  String get openChat;

  /// No description provided for @connect.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get connect;

  /// No description provided for @confirmKey.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận khoá'**
  String get confirmKey;

  /// No description provided for @youAreBlockingUnblockThemIn.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang chặn {name}. Bỏ chặn trong hồ sơ của họ để nhắn tin.'**
  String youAreBlockingUnblockThemIn(Object name);

  /// No description provided for @youConfirmedSKeyBefore.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xác nhận khoá của {name} trước đây.'**
  String youConfirmedSKeyBefore(Object name);

  /// No description provided for @hahaWillOpenAChatWith.
  ///
  /// In vi, this message translates to:
  /// **'Haha sẽ mở đoạn chat với người này và báo cho họ biết bạn đã xác nhận khoá của họ.'**
  String get hahaWillOpenAChatWith;

  /// No description provided for @sKeyWillBeMarkedAs.
  ///
  /// In vi, this message translates to:
  /// **'Khoá của {name} sẽ được đánh dấu đã xác minh, và {name2} sẽ được báo rằng bạn đã xác nhận khoá của họ.'**
  String sKeyWillBeMarkedAs(Object name, Object name2);

  /// No description provided for @couldNotConnectPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được. Vui lòng thử lại.'**
  String get couldNotConnectPleaseTryAgain;

  /// No description provided for @thisPersonIsAlreadyInThe.
  ///
  /// In vi, this message translates to:
  /// **'Người này đã ở trong nhóm.'**
  String get thisPersonIsAlreadyInThe;

  /// No description provided for @groupKeySentToPeople.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi khoá nhóm cho {added} người'**
  String groupKeySentToPeople(int added);

  /// No description provided for @couldNotAddPleaseTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Không thêm được. Vui lòng thử lại.'**
  String get couldNotAddPleaseTryAgain;

  /// No description provided for @newGroup2.
  ///
  /// In vi, this message translates to:
  /// **'{groupName} · nhóm mới'**
  String newGroup2(Object groupName);

  /// No description provided for @members3.
  ///
  /// In vi, this message translates to:
  /// **'{m} · {membersLength} thành viên'**
  String members3(Object m, int membersLength);

  /// No description provided for @selectPeople.
  ///
  /// In vi, this message translates to:
  /// **'Chọn {count} người'**
  String selectPeople(int count);

  /// No description provided for @addPeople.
  ///
  /// In vi, this message translates to:
  /// **'Thêm {count} người'**
  String addPeople(int count);

  /// No description provided for @pasteAPublicKeyNpub1.
  ///
  /// In vi, this message translates to:
  /// **'Dán khoá công khai (npub1...)'**
  String get pasteAPublicKeyNpub1;

  /// No description provided for @add.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get add;

  /// No description provided for @contacts.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ'**
  String get contacts;

  /// No description provided for @noPrivateChatsYetPasteThe.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đoạn chat riêng nào. Dán khoá công khai của người bạn muốn thêm, hoặc gửi khoá nhóm cho họ sau khi tạo.'**
  String get noPrivateChatsYetPasteThe;

  /// No description provided for @alreadyInTheGroup.
  ///
  /// In vi, this message translates to:
  /// **'Đã ở trong nhóm'**
  String get alreadyInTheGroup;

  /// No description provided for @selected.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn'**
  String get selected;

  /// No description provided for @notSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn'**
  String get notSelected;

  /// No description provided for @couldNotJoinTheGroupPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không tham gia được nhóm. Vui lòng thử lại.'**
  String get couldNotJoinTheGroupPlease;

  /// No description provided for @couldNotFollowTheChannelPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không theo dõi được kênh. Vui lòng thử lại.'**
  String get couldNotFollowTheChannelPlease;

  /// No description provided for @openGroup.
  ///
  /// In vi, this message translates to:
  /// **'Mở nhóm'**
  String get openGroup;

  /// No description provided for @openChannel.
  ///
  /// In vi, this message translates to:
  /// **'Mở kênh'**
  String get openChannel;

  /// No description provided for @follow.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi'**
  String get follow;

  /// No description provided for @joinGroup.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia nhóm'**
  String get joinGroup;

  /// No description provided for @channelCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã kênh'**
  String get channelCode;

  /// No description provided for @invalidGroupKeyCheckTheKey.
  ///
  /// In vi, this message translates to:
  /// **'Khoá nhóm không hợp lệ. Hãy kiểm tra lại khoá bạn được gửi.'**
  String get invalidGroupKeyCheckTheKey;

  /// No description provided for @invalidChannelCodeCheckTheCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã kênh không hợp lệ. Hãy kiểm tra lại mã bạn được gửi.'**
  String get invalidChannelCodeCheckTheCode;

  /// No description provided for @enterTheGroupKeyYouWere.
  ///
  /// In vi, this message translates to:
  /// **'Nhập khoá nhóm bạn được gửi, hoặc quét mã QR khoá nhóm.'**
  String get enterTheGroupKeyYouWere;

  /// No description provided for @pasteTheChannelCodeYouWere.
  ///
  /// In vi, this message translates to:
  /// **'Dán mã kênh bạn được gửi, hoặc quét mã QR kênh.'**
  String get pasteTheChannelCodeYouWere;

  /// No description provided for @preview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get preview;

  /// No description provided for @lookingForTheGroupOnThe.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm nhóm trên mạng Nostr…'**
  String get lookingForTheGroupOnThe;

  /// No description provided for @lookingForTheChannelOnThe.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm kênh trên mạng Nostr…'**
  String get lookingForTheChannelOnThe;

  /// No description provided for @cannotCheckRightNowCheckYour.
  ///
  /// In vi, this message translates to:
  /// **'Không kiểm tra được lúc này. Hãy kiểm tra kết nối mạng rồi thử lại.'**
  String get cannotCheckRightNowCheckYour;

  /// No description provided for @group.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm'**
  String get group;

  /// No description provided for @groupMembers2.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm · {count} thành viên'**
  String groupMembers2(int count);

  /// No description provided for @theKeyIsValidButNo.
  ///
  /// In vi, this message translates to:
  /// **'Khoá hợp lệ nhưng chưa thấy thông tin nhóm trên relay. Bạn vẫn xin vào được: chủ nhóm duyệt xong bạn mới đọc được tin, tên nhóm sẽ cập nhật khi có tin mới.'**
  String get theKeyIsValidButNo;

  /// No description provided for @theCodeIsValidButNo.
  ///
  /// In vi, this message translates to:
  /// **'Mã hợp lệ nhưng chưa thấy thông tin kênh trên relay. Bạn vẫn theo dõi được; tên kênh sẽ cập nhật khi chủ kênh đăng bài.'**
  String get theCodeIsValidButNo;

  /// No description provided for @youAreAlreadyInThisGroup.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã ở trong nhóm này.'**
  String get youAreAlreadyInThisGroup;

  /// No description provided for @youAlreadyHaveThisChannel.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có kênh này.'**
  String get youAlreadyHaveThisChannel;

  /// No description provided for @groupMessagesAreEncryptedWithThe.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhóm được mã hoá bằng khoá nhóm'**
  String get groupMessagesAreEncryptedWithThe;

  /// No description provided for @onlyTheChannelOwnerCanPost.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chủ kênh được đăng bài'**
  String get onlyTheChannelOwnerCanPost;

  /// No description provided for @couldNotCreateTheGroupPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được nhóm. Vui lòng thử lại.'**
  String get couldNotCreateTheGroupPlease;

  /// No description provided for @couldNotCreateTheChannelPlease.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được kênh. Vui lòng thử lại.'**
  String get couldNotCreateTheChannelPlease;

  /// No description provided for @createGroup.
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhóm'**
  String get createGroup;

  /// No description provided for @createChannel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo kênh'**
  String get createChannel;

  /// No description provided for @groupName.
  ///
  /// In vi, this message translates to:
  /// **'Tên nhóm'**
  String get groupName;

  /// No description provided for @channelName.
  ///
  /// In vi, this message translates to:
  /// **'Tên kênh'**
  String get channelName;

  /// No description provided for @exampleProjectTeam.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Nhóm dự án'**
  String get exampleProjectTeam;

  /// No description provided for @exampleTeamNews.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Tin tức của nhóm'**
  String get exampleTeamNews;

  /// No description provided for @everyoneYouAddGetsTheGroup.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người được thêm sẽ nhận khoá nhóm qua tin nhắn riêng đã mã hoá. Bạn cũng có thể gửi khoá nhóm cho người khác sau khi tạo.'**
  String get everyoneYouAddGetsTheGroup;

  /// No description provided for @description.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả'**
  String get description;

  /// No description provided for @whatIsThisChannelAboutOptional.
  ///
  /// In vi, this message translates to:
  /// **'Kênh này nói về điều gì? (tuỳ chọn)'**
  String get whatIsThisChannelAboutOptional;

  /// No description provided for @aboutPublicChannels.
  ///
  /// In vi, this message translates to:
  /// **'Kênh công khai'**
  String get aboutPublicChannels;

  /// No description provided for @onlyYouCanPostToThis.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bạn được đăng bài lên kênh này.'**
  String get onlyYouCanPostToThis;

  /// No description provided for @anyoneWithTheChannelQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Ai có mã QR kênh đều theo dõi và đọc được.'**
  String get anyoneWithTheChannelQrCode;

  /// No description provided for @postsArePublicNotEncryptedLike.
  ///
  /// In vi, this message translates to:
  /// **'Bài đăng là công khai, không mã hoá như tin nhắn riêng.'**
  String get postsArePublicNotEncryptedLike;

  /// No description provided for @remove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ {name}'**
  String remove(Object name);

  /// No description provided for @groupKeyCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép khoá nhóm'**
  String get groupKeyCopied;

  /// No description provided for @channelCodeCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã kênh'**
  String get channelCodeCopied;

  /// No description provided for @hahaGroupKey.
  ///
  /// In vi, this message translates to:
  /// **'Khoá nhóm Haha'**
  String get hahaGroupKey;

  /// No description provided for @hahaChannel.
  ///
  /// In vi, this message translates to:
  /// **'Kênh Haha'**
  String get hahaChannel;

  /// No description provided for @joinTheGroupOnHahaOr.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia nhóm \"{roomName}\" trên Haha: {link}\nHoặc nhập khoá nhóm: {shareCode}'**
  String joinTheGroupOnHahaOr(Object roomName, Object link, Object shareCode);

  /// No description provided for @followTheChannelOnHahaChannel.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi kênh \"{roomName}\" trên Haha: {link}\nMã kênh: {shareCode}'**
  String followTheChannelOnHahaChannel(
    Object roomName,
    Object link,
    Object shareCode,
  );

  /// No description provided for @noAppToShareWithCopy.
  ///
  /// In vi, this message translates to:
  /// **'Không có ứng dụng nào để chia sẻ. Hãy sao chép mã rồi gửi.'**
  String get noAppToShareWithCopy;

  /// No description provided for @couldNotShareCopyTheCode.
  ///
  /// In vi, this message translates to:
  /// **'Không chia sẻ được. Hãy sao chép mã rồi gửi.'**
  String get couldNotShareCopyTheCode;

  /// No description provided for @shareKey.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ khoá'**
  String get shareKey;

  /// No description provided for @shareChannelCode.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ mã kênh'**
  String get shareChannelCode;

  /// No description provided for @openGroup2.
  ///
  /// In vi, this message translates to:
  /// **'Vào nhóm'**
  String get openGroup2;

  /// No description provided for @openChannel2.
  ///
  /// In vi, this message translates to:
  /// **'Vào kênh'**
  String get openChannel2;

  /// No description provided for @groupKeyQrCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR khoá nhóm'**
  String get groupKeyQrCode;

  /// No description provided for @anyoneWithThisKeyCanAsk.
  ///
  /// In vi, this message translates to:
  /// **'Ai có khoá này đều xin vào nhóm được; chủ nhóm duyệt rồi họ mới đọc và gửi tin. Chỉ gửi cho người bạn tin.'**
  String get anyoneWithThisKeyCanAsk;

  /// No description provided for @anyoneWhoScansThisCodeCan.
  ///
  /// In vi, this message translates to:
  /// **'Ai quét mã này đều theo dõi được kênh. Chỉ bạn được đăng bài.'**
  String get anyoneWhoScansThisCodeCan;

  /// No description provided for @anyoneWhoScansThisCodeCan2.
  ///
  /// In vi, this message translates to:
  /// **'Ai quét mã này đều theo dõi được kênh. Chỉ chủ kênh được đăng bài.'**
  String get anyoneWhoScansThisCodeCan2;

  /// No description provided for @about.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu'**
  String get about;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @privateMessagingOverNostr.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin riêng tư qua Nostr'**
  String get privateMessagingOverNostr;

  /// No description provided for @version100.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản 1.0.0'**
  String get version100;

  /// No description provided for @aboutHaha.
  ///
  /// In vi, this message translates to:
  /// **'VỀ HAHA'**
  String get aboutHaha;

  /// No description provided for @messagingOverTheInternet.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin qua Internet'**
  String get messagingOverTheInternet;

  /// No description provided for @messagesGoThroughTheNostrNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Gửi tin qua mạng Nostr trên Internet. Không cần máy chủ riêng, không dùng Bluetooth.'**
  String get messagesGoThroughTheNostrNetwork;

  /// No description provided for @privateGroupChats.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm chat riêng tư'**
  String get privateGroupChats;

  /// No description provided for @createGroupsInviteFriendsWithThe.
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhóm và thêm bạn bè, hoặc chia sẻ khoá nhóm: chủ nhóm duyệt người xin vào. Tin nhóm được mã hoá.'**
  String get createGroupsInviteFriendsWithThe;

  /// No description provided for @endToEndEncryption.
  ///
  /// In vi, this message translates to:
  /// **'Mã hoá đầu cuối'**
  String get endToEndEncryption;

  /// No description provided for @privateMessagesAreEncryptedOnlyYou.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn riêng được mã hoá, chỉ bạn và người nhận đọc được.'**
  String get privateMessagesAreEncryptedOnlyYou;

  /// No description provided for @noTracking.
  ///
  /// In vi, this message translates to:
  /// **'Không theo dõi'**
  String get noTracking;

  /// No description provided for @noAccountNoPhoneNumberNo.
  ///
  /// In vi, this message translates to:
  /// **'Không tài khoản, không số điện thoại, không thu thập dữ liệu.'**
  String get noAccountNoPhoneNumberNo;

  /// No description provided for @howToUse.
  ///
  /// In vi, this message translates to:
  /// **'CÁCH DÙNG'**
  String get howToUse;

  /// No description provided for @tapThePenButtonToWrite.
  ///
  /// In vi, this message translates to:
  /// **'Chạm nút bút để nhắn tin mới'**
  String get tapThePenButtonToWrite;

  /// No description provided for @tapThePersonIconToSee.
  ///
  /// In vi, this message translates to:
  /// **'Chạm biểu tượng người để xem khoá của bạn'**
  String get tapThePersonIconToSee;

  /// No description provided for @tapTheRedToResendA.
  ///
  /// In vi, this message translates to:
  /// **'Chạm dấu ! đỏ để gửi lại tin nhắn bị lỗi'**
  String get tapTheRedToResendA;

  /// No description provided for @tapTheLogo3TimesTo.
  ///
  /// In vi, this message translates to:
  /// **'Chạm logo 3 lần để xoá toàn bộ dữ liệu'**
  String get tapTheLogo3TimesTo;

  /// No description provided for @switchBackToHaha.
  ///
  /// In vi, this message translates to:
  /// **'Đổi lại thành Haha?'**
  String get switchBackToHaha;

  /// No description provided for @switchTo.
  ///
  /// In vi, this message translates to:
  /// **'Đổi thành {label}?'**
  String switchTo(Object label);

  /// No description provided for @onTheHomeScreenHahaWill.
  ///
  /// In vi, this message translates to:
  /// **'Trên màn hình chính, Haha sẽ hiện là \"{label}\" với biểu tượng này. Biểu tượng cũ có thể biến mất khỏi màn hình chính: tìm \"{label2}\" trong danh sách ứng dụng rồi kéo ra màn hình chính.'**
  String onTheHomeScreenHahaWill(Object label, Object label2);

  /// No description provided for @switchText.
  ///
  /// In vi, this message translates to:
  /// **'Đổi'**
  String get switchText;

  /// No description provided for @switchedTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi thành {label}'**
  String switchedTo(Object label);

  /// No description provided for @couldNotChangeTheIconTry.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi được biểu tượng. Thử lại sau.'**
  String get couldNotChangeTheIconTry;

  /// No description provided for @changeHahaSNameAndIcon.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên và biểu tượng của Haha trên màn hình chính, để người nhìn lướt qua điện thoại không biết đây là ứng dụng nhắn tin. Bên trong vẫn là Haha.'**
  String get changeHahaSNameAndIcon;

  /// No description provided for @shownOnTheHomeScreenAs.
  ///
  /// In vi, this message translates to:
  /// **'Hiện trên màn hình chính là'**
  String get shownOnTheHomeScreenAs;

  /// No description provided for @notificationsAndAndroidSettingsAppsStill.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo và mục Ứng dụng trong Cài đặt của Android vẫn ghi \"Haha\". Xoá toàn bộ dữ liệu sẽ đưa biểu tượng về Haha.'**
  String get notificationsAndAndroidSettingsAppsStill;

  /// No description provided for @appIcon.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng ứng dụng'**
  String get appIcon;

  /// No description provided for @youWillGetMessagesFilesAnd2.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ nhận lại tin nhắn, file và lời mời của người này. Tin họ gửi lúc bị chặn không quay lại.'**
  String get youWillGetMessagesFilesAnd2;

  /// No description provided for @unblocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ chặn {displayName}'**
  String unblocked(Object displayName);

  /// No description provided for @keyBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã chặn khoá này'**
  String get keyBlocked;

  /// No description provided for @hahaIgnoresEveryMessageFileFriend.
  ///
  /// In vi, this message translates to:
  /// **'Haha bỏ qua mọi tin nhắn, file, lời mời kết bạn và lời mời vào nhóm của người bị chặn, không báo cho họ biết. Chặn vẫn giữ khi bạn xoá đoạn chat.'**
  String get hahaIgnoresEveryMessageFileFriend;

  /// No description provided for @blockAKey.
  ///
  /// In vi, this message translates to:
  /// **'Chặn một khoá'**
  String get blockAKey;

  /// No description provided for @blocked2.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CHẶN ({peopleLength})'**
  String blocked2(Object peopleLength);

  /// No description provided for @nobodyBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chặn ai.'**
  String get nobodyBlocked;

  /// No description provided for @thisIsNotANostrPublic.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải khoá công khai Nostr (npub…)'**
  String get thisIsNotANostrPublic;

  /// No description provided for @thisIsYourOwnKey.
  ///
  /// In vi, this message translates to:
  /// **'Đây là khoá của chính bạn'**
  String get thisIsYourOwnKey;

  /// No description provided for @blockedUsers.
  ///
  /// In vi, this message translates to:
  /// **'Người dùng đã chặn'**
  String get blockedUsers;

  /// No description provided for @relaysInUse.
  ///
  /// In vi, this message translates to:
  /// **'Relay đang dùng'**
  String get relaysInUse;

  /// No description provided for @connectedToRelays.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối {connectedCount}/{relaysLength} relay'**
  String connectedToRelays(Object connectedCount, Object relaysLength);

  /// No description provided for @lookingForNewRelays.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm relay mới…'**
  String get lookingForNewRelays;

  /// No description provided for @updatesItselfEveryWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tự cập nhật mỗi tuần'**
  String get updatesItselfEveryWeek;

  /// No description provided for @builtInRelays.
  ///
  /// In vi, this message translates to:
  /// **'Relay có sẵn ({builtInLength})'**
  String builtInRelays(Object builtInLength);

  /// No description provided for @noRelays.
  ///
  /// In vi, this message translates to:
  /// **'Không có relay nào'**
  String get noRelays;

  /// No description provided for @yourRelays.
  ///
  /// In vi, this message translates to:
  /// **'Relay bạn thêm ({mineLength}/{maxUserRelays})'**
  String yourRelays(Object mineLength, Object maxUserRelays);

  /// No description provided for @foundRelays.
  ///
  /// In vi, this message translates to:
  /// **'Relay tự tìm ({foundLength})'**
  String foundRelays(Object foundLength);

  /// No description provided for @lookingForFastRelaysOnNostr.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm relay nhanh từ nostr.watch…'**
  String get lookingForFastRelaysOnNostr;

  /// No description provided for @noRelayFasterThan1000Ms.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm được relay nào nhanh hơn 1000 ms'**
  String get noRelayFasterThan1000Ms;

  /// No description provided for @hahaAlwaysUsesIts5Built.
  ///
  /// In vi, this message translates to:
  /// **'Haha luôn dùng 5 relay có sẵn để mọi người dùng Haha gặp được nhau, và mỗi tuần tự tìm thêm relay có thời gian phản hồi dưới 1000 ms từ nostr.watch. Bạn tự thêm được tối đa 10 relay của mình (ví dụ relay riêng); relay bạn thêm luôn được dùng và được ghi vào danh sách hộp thư để người khác gửi tin cho bạn tới đó. Haha kết nối ít nhất 5, nhiều nhất 20 relay.'**
  String get hahaAlwaysUsesIts5Built;

  /// No description provided for @theTorNetworkIsOnlyUsed.
  ///
  /// In vi, this message translates to:
  /// **'Mạng Tor chỉ dùng cho kết nối tới relay (tin nhắn, nhóm, kênh). File đi thẳng giữa hai máy (đã mã hoá đầu cuối) nên máy bên kia thấy địa chỉ IP của bạn; Haha hỏi trước mỗi lần gửi hoặc nhận file.'**
  String get theTorNetworkIsOnlyUsed;

  /// No description provided for @directConnectionToRelays.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối thẳng tới relay'**
  String get directConnectionToRelays;

  /// No description provided for @throughTheTorNetworkRelaysCannot.
  ///
  /// In vi, this message translates to:
  /// **'Qua mạng Tor: relay không thấy địa chỉ IP của bạn'**
  String get throughTheTorNetworkRelaysCannot;

  /// No description provided for @connectingToTheTorNetworkThe2.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối mạng Tor… Lần đầu có thể mất vài phút'**
  String get connectingToTheTorNetworkThe2;

  /// No description provided for @cannotReachTheTorNetworkYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được mạng Tor, Haha đang thử lại'**
  String get cannotReachTheTorNetworkYet;

  /// No description provided for @throughTheTorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Qua mạng Tor'**
  String get throughTheTorNetwork;

  /// No description provided for @neverUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật lần nào'**
  String get neverUpdated;

  /// No description provided for @lastTime.
  ///
  /// In vi, this message translates to:
  /// **'Lần gần nhất: {last}'**
  String lastTime(Object last);

  /// No description provided for @nextTime.
  ///
  /// In vi, this message translates to:
  /// **'Lần sau: {next}'**
  String nextTime(Object next);

  /// No description provided for @lastTimeNostrWatchCouldNot.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước không lấy được dữ liệu nostr.watch, đã dùng relay dự phòng'**
  String get lastTimeNostrWatchCouldNot;

  /// No description provided for @relayAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm relay {host}'**
  String relayAdded(Object host);

  /// No description provided for @relayRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ relay {host}'**
  String relayRemoved(Object host);

  /// No description provided for @couldNotRemoveTheRelayTry.
  ///
  /// In vi, this message translates to:
  /// **'Không bỏ được relay. Thử lại sau.'**
  String get couldNotRemoveTheRelayTry;

  /// No description provided for @removeRelay.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ relay {host}'**
  String removeRelay(Object host);

  /// No description provided for @relaysAddedAlready.
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ {maxUserRelays} relay'**
  String relaysAddedAlready(Object maxUserRelays);

  /// No description provided for @addRelay.
  ///
  /// In vi, this message translates to:
  /// **'Thêm relay'**
  String get addRelay;

  /// No description provided for @removeARelayToAddAnother.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ bớt một relay để thêm relay khác'**
  String get removeARelayToAddAnother;

  /// No description provided for @connected.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối'**
  String get connected;

  /// No description provided for @connecting2.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối'**
  String get connecting2;

  /// No description provided for @notConnected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được'**
  String get notConnected;

  /// No description provided for @backup.
  ///
  /// In vi, this message translates to:
  /// **'Dự phòng'**
  String get backup;

  /// No description provided for @appearance.
  ///
  /// In vi, this message translates to:
  /// **'GIAO DIỆN'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống'**
  String get system;

  /// No description provided for @light.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get dark;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'NGÔN NGỮ'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ ứng dụng'**
  String get appLanguage;

  /// No description provided for @options.
  ///
  /// In vi, this message translates to:
  /// **'TUỲ CHỌN'**
  String get options;

  /// No description provided for @keepTheRelayConnectionWhenThe.
  ///
  /// In vi, this message translates to:
  /// **'Giữ kết nối relay khi đóng ứng dụng'**
  String get keepTheRelayConnectionWhenThe;

  /// No description provided for @hideMessageContentOnTheLock.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn nội dung tin nhắn trên màn hình khoá'**
  String get hideMessageContentOnTheLock;

  /// No description provided for @torNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Mạng Tor'**
  String get torNetwork;

  /// No description provided for @messagesGoThroughTorToHide.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn đi qua Tor để ẩn địa chỉ IP. Gửi file thẳng thì hỏi trước'**
  String get messagesGoThroughTorToHide;

  /// No description provided for @disguiseAsNotepadWeatherCalendarOr.
  ///
  /// In vi, this message translates to:
  /// **'Nguỵ trang thành Notepad, Weather, Calendar hoặc Recorder'**
  String get disguiseAsNotepadWeatherCalendarOr;

  /// No description provided for @showingAsOnTheHomeScreen.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiện là {label} trên màn hình chính'**
  String showingAsOnTheHomeScreen(Object label);

  /// No description provided for @nobodyBlockedBlockAKeyTo.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chặn ai. Chặn một khoá để không nhận tin của họ'**
  String get nobodyBlockedBlockAKeyTo;

  /// No description provided for @notReceivingMessagesFilesAndInvites.
  ///
  /// In vi, this message translates to:
  /// **'Không nhận tin, file và lời mời của {count} người'**
  String notReceivingMessagesFilesAndInvites(int count);

  /// No description provided for @appPermissions.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của ứng dụng'**
  String get appPermissions;

  /// No description provided for @checkTheNotificationAndBackgroundPermissions.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại quyền thông báo và chạy nền'**
  String get checkTheNotificationAndBackgroundPermissions;

  /// No description provided for @status.
  ///
  /// In vi, this message translates to:
  /// **'TRẠNG THÁI'**
  String get status;

  /// No description provided for @hahaPicksThemEveryWeekYou.
  ///
  /// In vi, this message translates to:
  /// **'Haha tự chọn mỗi tuần, bạn thêm được relay riêng'**
  String get hahaPicksThemEveryWeekYou;

  /// No description provided for @deleteAllData2.
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu'**
  String get deleteAllData2;

  /// No description provided for @sameAsTappingTheLogo3.
  ///
  /// In vi, this message translates to:
  /// **'Giống chạm logo 3 lần. Không thể hoàn tác.'**
  String get sameAsTappingTheLogo3;

  /// No description provided for @connectingToTheTorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối mạng Tor…'**
  String get connectingToTheTorNetwork;

  /// No description provided for @theFirstTimeCanTakeA.
  ///
  /// In vi, this message translates to:
  /// **'Lần đầu có thể mất vài phút'**
  String get theFirstTimeCanTakeA;

  /// No description provided for @cannotReachTheTorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được mạng Tor'**
  String get cannotReachTheTorNetwork;

  /// No description provided for @hahaWillTryAgainByItself.
  ///
  /// In vi, this message translates to:
  /// **'Haha sẽ tự thử lại. Kiểm tra Wi-Fi hoặc dữ liệu di động'**
  String get hahaWillTryAgainByItself;

  /// No description provided for @torIsHidingYourIpAddress.
  ///
  /// In vi, this message translates to:
  /// **'Tor đang ẩn địa chỉ IP của bạn'**
  String get torIsHidingYourIpAddress;

  /// No description provided for @receivingMessagesOverTheNostrNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận tin nhắn qua mạng Nostr'**
  String get receivingMessagesOverTheNostrNetwork;

  /// No description provided for @connectingToTheNostrNetworkThrough.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối tới mạng Nostr qua Tor'**
  String get connectingToTheNostrNetworkThrough;

  /// No description provided for @connectingToTheNostrNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối tới mạng Nostr'**
  String get connectingToTheNostrNetwork;

  /// No description provided for @disconnected.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối'**
  String get disconnected;

  /// No description provided for @checkWiFiOrMobileData.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra Wi-Fi hoặc dữ liệu di động'**
  String get checkWiFiOrMobileData;

  /// No description provided for @yourSecretKeyYourIdentityAll.
  ///
  /// In vi, this message translates to:
  /// **'Khoá bí mật (danh tính của bạn), tất cả đoạn chat, nhóm, kênh, các file đã lưu trong Download/Haha và mọi cài đặt trên điện thoại này sẽ bị xoá. Haha trở về như mới cài đặt. Không thể hoàn tác.'**
  String get yourSecretKeyYourIdentityAll;

  /// No description provided for @torIsReady.
  ///
  /// In vi, this message translates to:
  /// **'Tor đã sẵn sàng'**
  String get torIsReady;

  /// No description provided for @connectingToTheTorNetwork2.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối mạng Tor'**
  String get connectingToTheTorNetwork2;

  /// No description provided for @waitingForTor.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ Tor'**
  String get waitingForTor;

  /// No description provided for @openSourcePrivateDecentralized.
  ///
  /// In vi, this message translates to:
  /// **'Mã nguồn mở  ·  Riêng tư  ·  Phi tập trung'**
  String get openSourcePrivateDecentralized;

  /// No description provided for @removeThisRelay.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ relay này?'**
  String get removeThisRelay;

  /// No description provided for @hahaWillDisconnectFromAndRemove.
  ///
  /// In vi, this message translates to:
  /// **'Haha sẽ ngắt kết nối tới {host} và bỏ relay này khỏi danh sách hộp thư của bạn. Tin nhắn vẫn đi qua các relay khác.'**
  String hahaWillDisconnectFromAndRemove(Object host);

  /// No description provided for @removeRelay2.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ relay'**
  String get removeRelay2;

  /// No description provided for @couldNotCheckTheRelayTry.
  ///
  /// In vi, this message translates to:
  /// **'Không kiểm tra được relay. Thử lại sau.'**
  String get couldNotCheckTheRelayTry;

  /// No description provided for @couldNotAddTheRelayTry.
  ///
  /// In vi, this message translates to:
  /// **'Không thêm được relay. Thử lại sau.'**
  String get couldNotAddTheRelayTry;

  /// No description provided for @thisRelayDoesNotAcceptMessages.
  ///
  /// In vi, this message translates to:
  /// **'Relay này không nhận tin của người chưa đăng nhập (relay riêng, trả phí hoặc chỉ cho thành viên). Chỉ thêm khi relay cho phép khoá của bạn, nếu không tin nhắn sẽ không đi qua relay này.'**
  String get thisRelayDoesNotAcceptMessages;

  /// No description provided for @checkingTheRelay.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra relay…'**
  String get checkingTheRelay;

  /// No description provided for @typeTheAddressInAnyForm.
  ///
  /// In vi, this message translates to:
  /// **'Gõ địa chỉ dạng nào cũng được (relay.example.com, wss://…, ws://10.0.2.2:7000…). Haha thử kết nối và gửi một tin tạm trước, chỉ thêm relay kết nối được. Relay bạn thêm luôn được dùng và được ghi vào danh sách hộp thư, để người khác gửi tin cho bạn tới đó.'**
  String get typeTheAddressInAnyForm;

  /// No description provided for @addAnyway.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn thêm'**
  String get addAnyway;

  /// No description provided for @checkAndAdd.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra và thêm'**
  String get checkAndAdd;

  /// No description provided for @theFileChangedWhileItWas.
  ///
  /// In vi, this message translates to:
  /// **'File thay đổi trong lúc mã hoá'**
  String get theFileChangedWhileItWas;

  /// No description provided for @theEncryptedFileWasCutShort.
  ///
  /// In vi, this message translates to:
  /// **'Khối mã hoá bị cắt cụt'**
  String get theEncryptedFileWasCutShort;

  /// No description provided for @theEncryptedFileIsDamagedOr.
  ///
  /// In vi, this message translates to:
  /// **'Khối mã hoá bị hỏng hoặc sai khoá'**
  String get theEncryptedFileIsDamagedOr;

  /// No description provided for @theEncryptedFileIsTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Khối mã hoá quá ngắn'**
  String get theEncryptedFileIsTooShort;

  /// No description provided for @notAHahaFile.
  ///
  /// In vi, this message translates to:
  /// **'Không phải file Haha'**
  String get notAHahaFile;

  /// No description provided for @unsupportedFileVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản file không hỗ trợ: {magicLength}'**
  String unsupportedFileVersion(Object magicLength);

  /// No description provided for @invalidChunkSize.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ đoạn không hợp lệ: {chunkSize}'**
  String invalidChunkSize(Object chunkSize);

  /// No description provided for @attachment.
  ///
  /// In vi, this message translates to:
  /// **'File đính kèm'**
  String get attachment;

  /// No description provided for @file2.
  ///
  /// In vi, this message translates to:
  /// **'File: {fileName}'**
  String file2(Object fileName);

  /// No description provided for @signalTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tín hiệu quá dài'**
  String get signalTooLong;

  /// No description provided for @thisIsYourOwnKey2.
  ///
  /// In vi, this message translates to:
  /// **'Đây là khoá của chính mình'**
  String get thisIsYourOwnKey2;

  /// No description provided for @emptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn trống'**
  String get emptyMessage;

  /// No description provided for @messageTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn quá dài'**
  String get messageTooLong;

  /// No description provided for @theFileIsNotReadyTo.
  ///
  /// In vi, this message translates to:
  /// **'File chưa sẵn sàng để gửi'**
  String get theFileIsNotReadyTo;

  /// No description provided for @fileInformationTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin file quá dài'**
  String get fileInformationTooLong;

  /// No description provided for @theProxySentUnexpectedDataBefore.
  ///
  /// In vi, this message translates to:
  /// **'Proxy gửi dữ liệu lạ trước TLS'**
  String get theProxySentUnexpectedDataBefore;

  /// No description provided for @tlsHandshakeTimedOut.
  ///
  /// In vi, this message translates to:
  /// **'Hết thời gian bắt tay TLS'**
  String get tlsHandshakeTimedOut;

  /// No description provided for @invalidAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ không hợp lệ'**
  String get invalidAddress;

  /// No description provided for @hostNameTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tên máy quá dài'**
  String get hostNameTooLong;

  /// No description provided for @invalidCircuitIsolationKey.
  ///
  /// In vi, this message translates to:
  /// **'Khoá tách mạch không hợp lệ'**
  String get invalidCircuitIsolationKey;

  /// No description provided for @proxyTimedOut.
  ///
  /// In vi, this message translates to:
  /// **'Hết thời gian chờ proxy'**
  String get proxyTimedOut;

  /// No description provided for @theProxyIsNotSocks5.
  ///
  /// In vi, this message translates to:
  /// **'Proxy không phải SOCKS5'**
  String get theProxyIsNotSocks5;

  /// No description provided for @theProxyRefusedTheLoginMethod.
  ///
  /// In vi, this message translates to:
  /// **'Proxy từ chối cách đăng nhập'**
  String get theProxyRefusedTheLoginMethod;

  /// No description provided for @theProxyWantsAPassword.
  ///
  /// In vi, this message translates to:
  /// **'Proxy đòi mật khẩu'**
  String get theProxyWantsAPassword;

  /// No description provided for @theProxyRefusedTheLogin.
  ///
  /// In vi, this message translates to:
  /// **'Proxy từ chối đăng nhập'**
  String get theProxyRefusedTheLogin;

  /// No description provided for @theProxyChoseAnUnsupportedLogin.
  ///
  /// In vi, this message translates to:
  /// **'Proxy chọn cách đăng nhập không hỗ trợ'**
  String get theProxyChoseAnUnsupportedLogin;

  /// No description provided for @badSocks5Reply.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời SOCKS5 sai'**
  String get badSocks5Reply;

  /// No description provided for @generalProxyError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi chung của proxy'**
  String get generalProxyError;

  /// No description provided for @theProxyDoesNotAllowThe.
  ///
  /// In vi, this message translates to:
  /// **'Proxy không cho phép kết nối'**
  String get theProxyDoesNotAllowThe;

  /// No description provided for @networkUnreachable.
  ///
  /// In vi, this message translates to:
  /// **'Mạng không tới được'**
  String get networkUnreachable;

  /// No description provided for @hostUnreachable.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ không tới được'**
  String get hostUnreachable;

  /// No description provided for @connectionRefusedByTheHost.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ từ chối kết nối'**
  String get connectionRefusedByTheHost;

  /// No description provided for @connectionThroughTorTimedOut.
  ///
  /// In vi, this message translates to:
  /// **'Hết thời gian kết nối qua Tor'**
  String get connectionThroughTorTimedOut;

  /// No description provided for @theProxyDoesNotSupportThe.
  ///
  /// In vi, this message translates to:
  /// **'Proxy không hỗ trợ lệnh'**
  String get theProxyDoesNotSupportThe;

  /// No description provided for @theProxyDoesNotSupportThe2.
  ///
  /// In vi, this message translates to:
  /// **'Proxy không hỗ trợ kiểu địa chỉ'**
  String get theProxyDoesNotSupportThe2;

  /// No description provided for @theProxyReturnedError.
  ///
  /// In vi, this message translates to:
  /// **'Proxy trả lỗi {code}'**
  String theProxyReturnedError(Object code);

  /// No description provided for @proxyConnectionError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối proxy: {error}'**
  String proxyConnectionError(Object error);

  /// No description provided for @theProxyClosedTheConnection.
  ///
  /// In vi, this message translates to:
  /// **'Proxy đóng kết nối'**
  String get theProxyClosedTheConnection;

  /// No description provided for @nostrwatchexceptionNostrWatchDidNotAnswer.
  ///
  /// In vi, this message translates to:
  /// **'NostrWatchException: nostr.watch không trả lời'**
  String get nostrwatchexceptionNostrWatchDidNotAnswer;

  /// No description provided for @enterARelayAddress.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập địa chỉ relay.'**
  String get enterARelayAddress;

  /// No description provided for @theRelayAddressIsTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ relay quá dài.'**
  String get theRelayAddressIsTooLong;

  /// No description provided for @theRelayAddressMustStartWith.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ relay phải bắt đầu bằng wss://, ws://, https:// hoặc http://.'**
  String get theRelayAddressMustStartWith;

  /// No description provided for @invalidRelayAddressExampleWssRelay.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ relay không hợp lệ. Ví dụ: wss://relay.example.com hoặc ws://10.0.2.2:7000'**
  String get invalidRelayAddressExampleWssRelay;

  /// No description provided for @thisRelayIsAlreadyBuiltInto.
  ///
  /// In vi, this message translates to:
  /// **'Relay này đã có sẵn trong Haha.'**
  String get thisRelayIsAlreadyBuiltInto;

  /// No description provided for @youAlreadyAddedThisRelay.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã thêm relay này rồi.'**
  String get youAlreadyAddedThisRelay;

  /// No description provided for @youCanAddAtMostRelays.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ thêm được tối đa {maxUserRelays} relay.'**
  String youCanAddAtMostRelays(Object maxUserRelays);

  /// No description provided for @groupNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nhóm này'**
  String get groupNotFound;

  /// No description provided for @aGroupHasAtMostMembers.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tối đa {maxGroupMembers} thành viên'**
  String aGroupHasAtMostMembers(Object maxGroupMembers);

  /// No description provided for @giveTheChannelAName.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đặt tên kênh'**
  String get giveTheChannelAName;

  /// No description provided for @invalidChannelCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã kênh không hợp lệ'**
  String get invalidChannelCode;

  /// No description provided for @thisIsYourOwnPublicKey2.
  ///
  /// In vi, this message translates to:
  /// **'Đây là khoá công khai của chính bạn, không phải mã kênh'**
  String get thisIsYourOwnPublicKey2;

  /// No description provided for @channel.
  ///
  /// In vi, this message translates to:
  /// **'Kênh'**
  String get channel;

  /// No description provided for @notAChannel.
  ///
  /// In vi, this message translates to:
  /// **'Không phải kênh'**
  String get notAChannel;

  /// No description provided for @giveTheGroupAName.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đặt tên nhóm'**
  String get giveTheGroupAName;

  /// No description provided for @theGroupKeyDoesNotMatch.
  ///
  /// In vi, this message translates to:
  /// **'Khoá nhóm không khớp'**
  String get theGroupKeyDoesNotMatch;

  /// No description provided for @notAGroup.
  ///
  /// In vi, this message translates to:
  /// **'Không phải nhóm'**
  String get notAGroup;

  /// No description provided for @groupOrChannelNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nhóm hoặc kênh này'**
  String get groupOrChannelNotFound;

  /// No description provided for @aMember.
  ///
  /// In vi, this message translates to:
  /// **'Một thành viên'**
  String get aMember;

  /// No description provided for @aMember2.
  ///
  /// In vi, this message translates to:
  /// **'một thành viên'**
  String get aMember2;

  /// No description provided for @you2.
  ///
  /// In vi, this message translates to:
  /// **'bạn'**
  String get you2;

  /// No description provided for @youCreatedTheGroup.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tạo nhóm'**
  String get youCreatedTheGroup;

  /// No description provided for @youJoinedTheGroupWithThe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tham gia nhóm bằng khoá nhóm'**
  String get youJoinedTheGroupWithThe;

  /// No description provided for @addedYouToTheGroup.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã thêm bạn vào nhóm'**
  String addedYouToTheGroup(Object actor);

  /// No description provided for @joinedTheGroup.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã tham gia nhóm'**
  String joinedTheGroup(Object actor);

  /// No description provided for @leftTheGroup.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã rời nhóm'**
  String leftTheGroup(Object actor);

  /// No description provided for @andOthers.
  ///
  /// In vi, this message translates to:
  /// **'{join} và {namesLength} người khác'**
  String andOthers(Object join, int namesLength);

  /// No description provided for @added.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã thêm {shown}'**
  String added(Object actor, Object shown);

  /// No description provided for @youCreatedTheChannelOnlyYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tạo kênh · chỉ bạn được đăng bài'**
  String get youCreatedTheChannelOnlyYou;

  /// No description provided for @youAreFollowingThisChannel.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang theo dõi kênh này'**
  String get youAreFollowingThisChannel;

  /// No description provided for @couldNotOpenTheFilePicker.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được trình chọn file.'**
  String get couldNotOpenTheFilePicker;

  /// No description provided for @onlyFriendsCanSendEachOther3.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bạn bè mới gửi file cho nhau được. Hãy kết bạn trước.'**
  String get onlyFriendsCanSendEachOther3;

  /// No description provided for @invalidReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận không hợp lệ.'**
  String get invalidReceiver;

  /// No description provided for @theOriginalFileIsGoneCancel.
  ///
  /// In vi, this message translates to:
  /// **'Không còn file gốc để gửi lại. Hãy huỷ tin này và chọn lại file.'**
  String get theOriginalFileIsGoneCancel;

  /// No description provided for @noIdentityYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh tính.'**
  String get noIdentityYet;

  /// No description provided for @thisFileWasSentThroughThe.
  ///
  /// In vi, this message translates to:
  /// **'File này được gửi qua dịch vụ lưu file cũ, Haha không còn tải được.'**
  String get thisFileWasSentThroughThe;

  /// No description provided for @thisFileIsBeingSaved.
  ///
  /// In vi, this message translates to:
  /// **'File này đang được lưu.'**
  String get thisFileIsBeingSaved;

  /// No description provided for @messageNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tin nhắn.'**
  String get messageNotFound;

  /// No description provided for @theFileHasNotFinishedDownloading.
  ///
  /// In vi, this message translates to:
  /// **'File chưa tải xong.'**
  String get theFileHasNotFinishedDownloading;

  /// No description provided for @theFileWasRemovedFromThe.
  ///
  /// In vi, this message translates to:
  /// **'File đã bị xoá khỏi bộ nhớ đệm, Haha sẽ nhận lại khi máy người gửi mở Haha.'**
  String get theFileWasRemovedFromThe;

  /// No description provided for @thisPhoneNoLongerHasA.
  ///
  /// In vi, this message translates to:
  /// **'Máy không còn giữ bản sao của file này.'**
  String get thisPhoneNoLongerHasA;

  /// No description provided for @couldNotWriteToThePhone.
  ///
  /// In vi, this message translates to:
  /// **'Không ghi được vào bộ nhớ máy. Kiểm tra dung lượng trống.'**
  String get couldNotWriteToThePhone;

  /// No description provided for @couldNotDecryptTheFileIt.
  ///
  /// In vi, this message translates to:
  /// **'Không giải mã được file: file bị hỏng hoặc không phải gửi cho bạn.'**
  String get couldNotDecryptTheFileIt;

  /// No description provided for @noIdentityToSendMessagesYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh tính để gửi tin nhắn'**
  String get noIdentityToSendMessagesYet;

  /// No description provided for @youHaveANewMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có tin nhắn mới'**
  String get youHaveANewMessage;

  /// No description provided for @theTorNetworkIsNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Mạng Tor chưa sẵn sàng. Thử lại sau.'**
  String get theTorNetworkIsNotReady;

  /// No description provided for @noIdentityToUseGroupsAnd.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh tính để dùng nhóm và kênh'**
  String get noIdentityToUseGroupsAnd;

  /// No description provided for @youWillAlsoNoLongerBe.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn cũng không còn là bạn bè. '**
  String get youWillAlsoNoLongerBe;

  /// No description provided for @languageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @qrAddFriend.
  ///
  /// In vi, this message translates to:
  /// **'Kết bạn'**
  String get qrAddFriend;

  /// No description provided for @qrAcceptFriend.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý kết bạn'**
  String get qrAcceptFriend;

  /// No description provided for @qrAddFriendQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Kết bạn với {name}? Haha sẽ gửi lời mời kết bạn và báo cho {name2} biết bạn đã xác nhận khoá của họ. Khi họ đồng ý, hai bạn gửi file thẳng cho nhau được.'**
  String qrAddFriendQuestion(Object name, Object name2);

  /// No description provided for @qrAcceptFriendQuestion.
  ///
  /// In vi, this message translates to:
  /// **'{name} đã mời bạn kết bạn. Đồng ý để hai bạn gửi file thẳng cho nhau?'**
  String qrAcceptFriendQuestion(Object name);

  /// No description provided for @qrAlreadyFriends.
  ///
  /// In vi, this message translates to:
  /// **'Bạn và {name} đã là bạn bè.'**
  String qrAlreadyFriends(Object name);

  /// No description provided for @qrRequestPending.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi lời mời kết bạn, đang chờ {name} đồng ý.'**
  String qrRequestPending(Object name);

  /// No description provided for @qrAddFriendFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được lời mời kết bạn. Vui lòng thử lại.'**
  String get qrAddFriendFailed;

  /// No description provided for @groupNotMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được chủ nhóm duyệt vào nhóm này'**
  String get groupNotMember;

  /// No description provided for @groupOwnerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chủ nhóm được làm việc này'**
  String get groupOwnerOnly;

  /// No description provided for @groupCannotRemoveSelf.
  ///
  /// In vi, this message translates to:
  /// **'Chủ nhóm không tự xoá mình khỏi nhóm được'**
  String get groupCannotRemoveSelf;

  /// No description provided for @lineRequestedMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi yêu cầu tham gia, đang chờ chủ nhóm duyệt'**
  String get lineRequestedMe;

  /// No description provided for @lineRequest.
  ///
  /// In vi, this message translates to:
  /// **'{actor} xin tham gia nhóm'**
  String lineRequest(Object actor);

  /// No description provided for @lineApprovedMe.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã duyệt bạn vào nhóm'**
  String lineApprovedMe(Object actor);

  /// No description provided for @lineDeclinedMe.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã từ chối yêu cầu tham gia của bạn'**
  String lineDeclinedMe(Object actor);

  /// No description provided for @lineRemovedMe.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã xoá bạn khỏi nhóm'**
  String lineRemovedMe(Object actor);

  /// No description provided for @lineRemoved.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã xoá {shown} khỏi nhóm'**
  String lineRemoved(Object actor, Object shown);

  /// No description provided for @lineRekey.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã đổi khoá nhóm'**
  String lineRekey(Object actor);

  /// No description provided for @lineRekeyMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đổi khoá nhóm'**
  String get lineRekeyMe;

  /// No description provided for @lineDissolvedMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xoá nhóm'**
  String get lineDissolvedMe;

  /// No description provided for @lineDissolved.
  ///
  /// In vi, this message translates to:
  /// **'{actor} đã xoá nhóm'**
  String lineDissolved(String actor);

  /// No description provided for @roomDissolvedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm riêng tư · đã bị xoá'**
  String get roomDissolvedSubtitle;

  /// No description provided for @roomDissolvedBanner.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm này đã bị xoá. Tin nhắn cũ vẫn ở trên máy, không ai gửi được nữa.'**
  String get roomDissolvedBanner;

  /// No description provided for @deleteGroupForEveryone.
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhóm với mọi người'**
  String get deleteGroupForEveryone;

  /// No description provided for @deleteGroupForEveryoneSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn vẫn ở trên máy của từng người'**
  String get deleteGroupForEveryoneSubtitle;

  /// No description provided for @deleteGroupQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhóm với mọi người?'**
  String get deleteGroupQuestion;

  /// No description provided for @deleteGroupMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không ai gửi tin vào nhóm được nữa. Haha yêu cầu các relay xoá dữ liệu của nhóm; tin nhắn vẫn ở trên máy của từng thành viên. Không hoàn tác được.'**
  String get deleteGroupMessage;

  /// No description provided for @groupDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá nhóm'**
  String get groupDeleted;

  /// No description provided for @theOwner.
  ///
  /// In vi, this message translates to:
  /// **'Chủ nhóm'**
  String get theOwner;

  /// No description provided for @roomPendingBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ chủ nhóm duyệt. Bạn chưa xem hay gửi được tin nhắn trong nhóm này.'**
  String get roomPendingBanner;

  /// No description provided for @roomDeclinedBanner.
  ///
  /// In vi, this message translates to:
  /// **'Chủ nhóm đã từ chối yêu cầu tham gia. Bạn có thể xoá nhóm này khỏi máy.'**
  String get roomDeclinedBanner;

  /// No description provided for @roomRemovedBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã bị xoá khỏi nhóm này. Tin nhắn cũ vẫn ở trên máy, bạn không gửi được nữa.'**
  String get roomRemovedBanner;

  /// No description provided for @roomRequestsBanner.
  ///
  /// In vi, this message translates to:
  /// **'{count} người xin tham gia nhóm · Chạm để duyệt'**
  String roomRequestsBanner(int count);

  /// No description provided for @roomJoinRequests.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu tham gia · {count}'**
  String roomJoinRequests(int count);

  /// No description provided for @roomApprove.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt'**
  String get roomApprove;

  /// No description provided for @roomDecline.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get roomDecline;

  /// No description provided for @roomRemoveMember.
  ///
  /// In vi, this message translates to:
  /// **'Xoá khỏi nhóm'**
  String get roomRemoveMember;

  /// No description provided for @roomRemoveMemberQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá {name} khỏi nhóm?'**
  String roomRemoveMemberQuestion(Object name);

  /// No description provided for @roomRemoveMemberMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm sẽ có khoá mới, gửi riêng cho các thành viên còn lại. {name} không đọc được tin nhắn mới nữa.'**
  String roomRemoveMemberMessage(Object name);

  /// No description provided for @roomRotateKey.
  ///
  /// In vi, this message translates to:
  /// **'Đổi khoá nhóm'**
  String get roomRotateKey;

  /// No description provided for @roomRotateKeySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo khoá mới và gửi riêng cho mọi thành viên · Khoá {epoch}'**
  String roomRotateKeySubtitle(Object epoch);

  /// No description provided for @roomRotateKeyQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đổi khoá nhóm?'**
  String get roomRotateKeyQuestion;

  /// No description provided for @roomRotateKeyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Haha tạo khoá nhóm mới và gửi riêng cho từng thành viên. Khoá cũ và mã QR cũ không vào nhóm được nữa. Haha cũng tự đổi khoá mỗi 24 giờ.'**
  String get roomRotateKeyMessage;

  /// No description provided for @roomKeyChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi khoá nhóm'**
  String get roomKeyChanged;

  /// No description provided for @roomMemberRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá {name} khỏi nhóm'**
  String roomMemberRemoved(Object name);

  /// No description provided for @roomRequestApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt {name} vào nhóm'**
  String roomRequestApproved(Object name);

  /// No description provided for @roomRequestDeclined.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối {name}'**
  String roomRequestDeclined(Object name);

  /// No description provided for @roomActionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thực hiện được. Vui lòng thử lại.'**
  String get roomActionFailed;

  /// No description provided for @joinRequestSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu tham gia. Chủ nhóm duyệt xong bạn mới xem và gửi tin được.'**
  String get joinRequestSent;

  /// No description provided for @roomPendingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm riêng tư · đang chờ duyệt'**
  String get roomPendingSubtitle;

  /// No description provided for @roomDeclinedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm riêng tư · bị từ chối'**
  String get roomDeclinedSubtitle;

  /// No description provided for @roomRemovedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm riêng tư · đã bị xoá khỏi nhóm'**
  String get roomRemovedSubtitle;

  /// No description provided for @deleteGroupFromPhone.
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhóm khỏi máy'**
  String get deleteGroupFromPhone;

  /// No description provided for @mediaPlayVideo.
  ///
  /// In vi, this message translates to:
  /// **'Phát video'**
  String get mediaPlayVideo;

  /// No description provided for @mediaPlayAudio.
  ///
  /// In vi, this message translates to:
  /// **'Phát âm thanh'**
  String get mediaPlayAudio;

  /// No description provided for @mediaPlay.
  ///
  /// In vi, this message translates to:
  /// **'Phát'**
  String get mediaPlay;

  /// No description provided for @mediaPause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get mediaPause;

  /// No description provided for @mediaPreparing.
  ///
  /// In vi, this message translates to:
  /// **'Đang giải mã {percent}%'**
  String mediaPreparing(Object percent);

  /// No description provided for @mediaNotReady.
  ///
  /// In vi, this message translates to:
  /// **'File chưa sẵn sàng để phát.'**
  String get mediaNotReady;

  /// No description provided for @mediaCannotPlay.
  ///
  /// In vi, this message translates to:
  /// **'Không phát được file này.'**
  String get mediaCannotPlay;

  /// No description provided for @noRouteWhy.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao chưa nối thẳng được?'**
  String get noRouteWhy;

  /// No description provided for @noRouteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nối thẳng được'**
  String get noRouteTitle;

  /// No description provided for @noRouteBody.
  ///
  /// In vi, this message translates to:
  /// **'Haha chỉ gửi file thẳng giữa hai máy, không qua máy chủ trung gian nào giữ hay chuyển dữ liệu. Lần này cả hai mạng đều chặn kết nối đi vào (NAT đối xứng hoặc NAT của nhà mạng), nên chưa có đường thẳng.\n\nHaha tự thử lại khi mạng đổi và mỗi 5 phút. Bạn có thể giúp bằng cách: dùng Wi-Fi khác hoặc dữ liệu di động, bật IPv6 trên router, bật UPnP trên router nhà, hoặc để hai máy dùng cùng một mạng Wi-Fi.'**
  String get noRouteBody;

  /// No description provided for @replyMissing.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn gốc không còn trên máy'**
  String get replyMissing;

  /// No description provided for @actionReply.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời'**
  String get actionReply;

  /// No description provided for @replyingTo.
  ///
  /// In vi, this message translates to:
  /// **'Đang trả lời {name}'**
  String replyingTo(Object name);

  /// No description provided for @cancelReply.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ trả lời'**
  String get cancelReply;

  /// No description provided for @reactionsLabel.
  ///
  /// In vi, this message translates to:
  /// **'{emoji} {count}'**
  String reactionsLabel(Object emoji, Object count);

  /// No description provided for @reactWith.
  ///
  /// In vi, this message translates to:
  /// **'Thả cảm xúc {emoji}'**
  String reactWith(Object emoji);

  /// No description provided for @lockBiometricReason.
  ///
  /// In vi, this message translates to:
  /// **'Mở khoá Haha'**
  String get lockBiometricReason;

  /// No description provided for @lockWrongPin.
  ///
  /// In vi, this message translates to:
  /// **'Sai mã PIN. Thử lại.'**
  String get lockWrongPin;

  /// No description provided for @lockTooManyTries.
  ///
  /// In vi, this message translates to:
  /// **'Sai quá nhiều lần. Thử lại sau {seconds} giây.'**
  String lockTooManyTries(Object seconds);

  /// No description provided for @lockEnterPin.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã PIN của Haha'**
  String get lockEnterPin;

  /// No description provided for @lockUseBiometric.
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng vân tay hoặc khuôn mặt'**
  String get lockUseBiometric;

  /// No description provided for @lockDigitsEntered.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập {count} trên 6 số'**
  String lockDigitsEntered(Object count);

  /// No description provided for @lockDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá số'**
  String get lockDelete;

  /// No description provided for @lockPinsDiffer.
  ///
  /// In vi, this message translates to:
  /// **'Hai lần nhập không giống nhau. Chọn lại mã PIN.'**
  String get lockPinsDiffer;

  /// No description provided for @lockSetPinTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN khoá ứng dụng'**
  String get lockSetPinTitle;

  /// No description provided for @lockChoosePin.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mã PIN 6 số'**
  String get lockChoosePin;

  /// No description provided for @lockRepeatPin.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mã PIN'**
  String get lockRepeatPin;

  /// No description provided for @lockConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mã PIN'**
  String get lockConfirmTitle;

  /// No description provided for @security.
  ///
  /// In vi, this message translates to:
  /// **'BẢO MẬT'**
  String get security;

  /// No description provided for @settingsAppLock.
  ///
  /// In vi, this message translates to:
  /// **'Khoá ứng dụng'**
  String get settingsAppLock;

  /// No description provided for @settingsAppLockSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi mã PIN 6 số khi mở Haha và khi quay lại sau 30 giây'**
  String get settingsAppLockSubtitle;

  /// No description provided for @settingsChangePin.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mã PIN'**
  String get settingsChangePin;

  /// No description provided for @settingsBiometric.
  ///
  /// In vi, this message translates to:
  /// **'Mở khoá bằng vân tay / khuôn mặt'**
  String get settingsBiometric;

  /// No description provided for @settingsBiometricSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn dùng được mã PIN'**
  String get settingsBiometricSubtitle;

  /// No description provided for @settingsBiometricMissing.
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa cài vân tay hoặc khuôn mặt'**
  String get settingsBiometricMissing;

  /// No description provided for @settingsScreenshotBlock.
  ///
  /// In vi, this message translates to:
  /// **'Chặn chụp màn hình'**
  String get settingsScreenshotBlock;

  /// No description provided for @settingsScreenshotBlockSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Không chụp hay quay màn hình Haha được, ẩn nội dung trong danh sách ứng dụng gần đây'**
  String get settingsScreenshotBlockSubtitle;

  /// No description provided for @lockOn.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật khoá ứng dụng'**
  String get lockOn;

  /// No description provided for @lockOff.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt khoá ứng dụng'**
  String get lockOff;

  /// No description provided for @pinChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mã PIN'**
  String get pinChanged;

  /// No description provided for @latencyNone.
  ///
  /// In vi, this message translates to:
  /// **'không phản hồi'**
  String get latencyNone;

  /// No description provided for @latencyMs.
  ///
  /// In vi, this message translates to:
  /// **'{ms} ms'**
  String latencyMs(Object ms);

  /// No description provided for @notifMarkRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc'**
  String get notifMarkRead;

  /// No description provided for @notifReply.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời'**
  String get notifReply;

  /// No description provided for @notifReplyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin...'**
  String get notifReplyHint;

  /// No description provided for @nativeChannelMessages.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get nativeChannelMessages;

  /// No description provided for @nativeChannelMessagesDescription.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo khi có tin nhắn mới'**
  String get nativeChannelMessagesDescription;

  /// No description provided for @nativeChannelKeepAlive.
  ///
  /// In vi, this message translates to:
  /// **'Chạy nền'**
  String get nativeChannelKeepAlive;

  /// No description provided for @nativeChannelKeepAliveDescription.
  ///
  /// In vi, this message translates to:
  /// **'Giữ kết nối để nhận tin nhắn khi đóng ứng dụng'**
  String get nativeChannelKeepAliveDescription;

  /// No description provided for @nativeKeepAlive.
  ///
  /// In vi, this message translates to:
  /// **'Haha đang chạy nền để nhận tin nhắn'**
  String get nativeKeepAlive;

  /// No description provided for @permissionStateOn.
  ///
  /// In vi, this message translates to:
  /// **'{name}: đang bật'**
  String permissionStateOn(Object name);

  /// No description provided for @permissionStateOff.
  ///
  /// In vi, this message translates to:
  /// **'{name}: đang tắt'**
  String permissionStateOff(Object name);

  /// No description provided for @fileMessageText.
  ///
  /// In vi, this message translates to:
  /// **'File {fileName}, gửi thẳng qua Haha'**
  String fileMessageText(Object fileName);

  /// No description provided for @colorTheme.
  ///
  /// In vi, this message translates to:
  /// **'Màu giao diện'**
  String get colorTheme;

  /// No description provided for @colorThemeHahaBlue.
  ///
  /// In vi, this message translates to:
  /// **'Xanh Haha (mặc định)'**
  String get colorThemeHahaBlue;

  /// No description provided for @colorThemeCustomSolid.
  ///
  /// In vi, this message translates to:
  /// **'Màu đơn tự chọn'**
  String get colorThemeCustomSolid;

  /// No description provided for @colorThemeCustomGradient.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển màu tự chọn'**
  String get colorThemeCustomGradient;

  /// No description provided for @colorThemeIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một màu đơn hoặc dải chuyển màu cho nút, liên kết, bong bóng tin nhắn của bạn và nền đoạn chat. Sáng / tối vẫn chọn ở Cài đặt.'**
  String get colorThemeIntro;

  /// No description provided for @colorThemeSolid.
  ///
  /// In vi, this message translates to:
  /// **'Màu đơn'**
  String get colorThemeSolid;

  /// No description provided for @colorThemeGradient.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển màu'**
  String get colorThemeGradient;

  /// No description provided for @colorThemePreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get colorThemePreview;

  /// No description provided for @colorThemePreviewIncoming.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn! Màu mới thế nào?'**
  String get colorThemePreviewIncoming;

  /// No description provided for @colorThemePreviewOutgoing.
  ///
  /// In vi, this message translates to:
  /// **'Đẹp lắm, mình thích!'**
  String get colorThemePreviewOutgoing;

  /// No description provided for @colorThemePreviewButton.
  ///
  /// In vi, this message translates to:
  /// **'Nút chính'**
  String get colorThemePreviewButton;

  /// No description provided for @colorThemePresets.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu có sẵn'**
  String get colorThemePresets;

  /// No description provided for @colorThemeCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tự chọn'**
  String get colorThemeCustom;

  /// No description provided for @colorThemeColors.
  ///
  /// In vi, this message translates to:
  /// **'Các màu'**
  String get colorThemeColors;

  /// No description provided for @colorThemeColorN.
  ///
  /// In vi, this message translates to:
  /// **'Màu {n}'**
  String colorThemeColorN(Object n);

  /// No description provided for @colorThemeAddColor.
  ///
  /// In vi, this message translates to:
  /// **'Thêm màu'**
  String get colorThemeAddColor;

  /// No description provided for @colorThemeRemoveColor.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ màu {n}'**
  String colorThemeRemoveColor(Object n);

  /// No description provided for @colorThemeDirection.
  ///
  /// In vi, this message translates to:
  /// **'Hướng chuyển màu'**
  String get colorThemeDirection;

  /// No description provided for @gradientDiagonal.
  ///
  /// In vi, this message translates to:
  /// **'Chéo xuống'**
  String get gradientDiagonal;

  /// No description provided for @gradientHorizontal.
  ///
  /// In vi, this message translates to:
  /// **'Ngang'**
  String get gradientHorizontal;

  /// No description provided for @gradientVertical.
  ///
  /// In vi, this message translates to:
  /// **'Dọc'**
  String get gradientVertical;

  /// No description provided for @gradientDiagonalUp.
  ///
  /// In vi, this message translates to:
  /// **'Chéo lên'**
  String get gradientDiagonalUp;

  /// No description provided for @colorThemeReset.
  ///
  /// In vi, this message translates to:
  /// **'Về màu mặc định'**
  String get colorThemeReset;

  /// No description provided for @colorPickerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn màu'**
  String get colorPickerTitle;

  /// No description provided for @colorPickerHue.
  ///
  /// In vi, this message translates to:
  /// **'Sắc màu'**
  String get colorPickerHue;

  /// No description provided for @colorPickerSaturation.
  ///
  /// In vi, this message translates to:
  /// **'Độ đậm'**
  String get colorPickerSaturation;

  /// No description provided for @colorPickerBrightness.
  ///
  /// In vi, this message translates to:
  /// **'Độ sáng'**
  String get colorPickerBrightness;

  /// No description provided for @colorPickerHex.
  ///
  /// In vi, this message translates to:
  /// **'Mã màu (hex)'**
  String get colorPickerHex;

  /// No description provided for @colorPickerHexInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập 6 chữ số hex, ví dụ 2AABEE'**
  String get colorPickerHexInvalid;

  /// No description provided for @colorPickerAdjusted.
  ///
  /// In vi, this message translates to:
  /// **'Màu này quá sáng hoặc quá tối nên được chỉnh nhẹ để chữ trắng vẫn dễ đọc.'**
  String get colorPickerAdjusted;

  /// No description provided for @themeBlue.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get themeBlue;

  /// No description provided for @themeIndigo.
  ///
  /// In vi, this message translates to:
  /// **'Chàm'**
  String get themeIndigo;

  /// No description provided for @themePurple.
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get themePurple;

  /// No description provided for @themePink.
  ///
  /// In vi, this message translates to:
  /// **'Hồng'**
  String get themePink;

  /// No description provided for @themeRed.
  ///
  /// In vi, this message translates to:
  /// **'Đỏ'**
  String get themeRed;

  /// No description provided for @themeOrange.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get themeOrange;

  /// No description provided for @themeGreen.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get themeGreen;

  /// No description provided for @themeTeal.
  ///
  /// In vi, this message translates to:
  /// **'Xanh mòng két'**
  String get themeTeal;

  /// No description provided for @themeSlate.
  ///
  /// In vi, this message translates to:
  /// **'Xám xanh'**
  String get themeSlate;

  /// No description provided for @themeHahaSky.
  ///
  /// In vi, this message translates to:
  /// **'Trời Haha'**
  String get themeHahaSky;

  /// No description provided for @themeViolet.
  ///
  /// In vi, this message translates to:
  /// **'Tím violet'**
  String get themeViolet;

  /// No description provided for @themeSunset.
  ///
  /// In vi, this message translates to:
  /// **'Hoàng hôn'**
  String get themeSunset;

  /// No description provided for @themeForest.
  ///
  /// In vi, this message translates to:
  /// **'Rừng xanh'**
  String get themeForest;

  /// No description provided for @themeBerry.
  ///
  /// In vi, this message translates to:
  /// **'Quả mọng'**
  String get themeBerry;

  /// No description provided for @themeAurora.
  ///
  /// In vi, this message translates to:
  /// **'Cực quang'**
  String get themeAurora;

  /// No description provided for @themeOcean.
  ///
  /// In vi, this message translates to:
  /// **'Đại dương'**
  String get themeOcean;

  /// No description provided for @themeNight.
  ///
  /// In vi, this message translates to:
  /// **'Màn đêm'**
  String get themeNight;

  /// No description provided for @colorThemeInUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng: {name}'**
  String colorThemeInUse(Object name);

  /// No description provided for @aboutPublicChannelsText.
  ///
  /// In vi, this message translates to:
  /// **'Đăng tin cho mọi người theo dõi bằng mã kênh. Chỉ chủ kênh đăng được, tin không hết hạn.'**
  String get aboutPublicChannelsText;

  /// No description provided for @aboutDirectFiles.
  ///
  /// In vi, this message translates to:
  /// **'Gửi file thẳng'**
  String get aboutDirectFiles;

  /// No description provided for @aboutDirectFilesText.
  ///
  /// In vi, this message translates to:
  /// **'File mọi loại, mọi kích thước đi thẳng giữa máy của hai người bạn, không qua máy chủ nào.'**
  String get aboutDirectFilesText;

  /// No description provided for @tipHoldMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn giữ tin nhắn để trả lời hoặc thả cảm xúc'**
  String get tipHoldMessage;

  /// No description provided for @lockTooManyTriesMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Sai quá nhiều lần. Thử lại sau {minutes} phút.'**
  String lockTooManyTriesMinutes(Object minutes);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
