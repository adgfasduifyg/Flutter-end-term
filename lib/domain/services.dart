import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart' show Widget, WidgetBuilder;

import 'app_icon.dart';
import 'chat_models.dart';
import 'color_theme.dart';
import 'file_models.dart';
import 'qr_models.dart';
import 'relay_models.dart';
import '../l10n/l10n.dart';

/// Contracts between the UI and the rest of the app. The UI only talks to
/// these interfaces (through `AppScope`), never to Isar, relays or channels
/// directly, so screens can be tested with fakes.

/// The user's Nostr identity. No account: a key pair generated on the phone.
abstract class IdentityService {
  bool get hasIdentity;

  /// Generates and stores a new key pair (secret key in Android Keystore-backed
  /// secure storage). Does nothing if one already exists.
  Future<void> createIdentityIfMissing();

  /// 64-char lowercase hex public key. Throws if there is no identity.
  String get publicKeyHex;

  /// Bech32 `npub1...` form of [publicKeyHex].
  String get npub;

  /// Default name derived from the public key, e.g. "anon1630".
  String get anonName;

  /// Optional nickname the user picked (kept on the phone; sent to contacts
  /// only inside encrypted messages). Null means [anonName] is used.
  ValueListenable<String?> get nickname;
  Future<void> setNickname(String? nickname);
}

/// Chats and messages as the UI sees them (decrypted view models).
abstract class ChatRepository {
  /// All chats, favorites first, then newest message first. Emits on change.
  Stream<List<ChatSummary>> watchChats();

  /// Messages of one chat, oldest first. Emits on change.
  Stream<List<ChatMessage>> watchMessages(String peerPubkey);

  /// Null when the contact does not exist. Emits on change.
  Stream<ContactDetails?> watchContact(String peerPubkey);

  /// Creates the contact/chat if missing. [localName] may be null.
  Future<void> ensureContact(String peerPubkey, {String? localName});
  Future<void> renameContact(String peerPubkey, String? localName);
  Future<void> setFavorite(String peerPubkey, bool value);

  /// Block system: blocks or unblocks [peerPubkey]. Works without a chat
  /// (blocking a pasted key), and the block outlives a deleted chat. A
  /// blocked key's messages, files, friend requests, group invites, group
  /// messages and direct-transfer signals are dropped without an answer.
  /// Throws [ArgumentError] for an invalid key.
  Future<void> setBlocked(String peerPubkey, bool value);

  /// Block system: everyone the user blocked, newest first ("Người dùng đã
  /// chặn" in Settings). Emits on change.
  Stream<List<BlockedPerson>> watchBlockedUsers();
  Future<void> setVerified(String peerPubkey, bool value);

  /// Resets the unread counter of a chat.
  Future<void> markChatRead(String peerPubkey);

  /// Deletes the chat and all its messages from this phone.
  Future<void> deleteChat(String peerPubkey);
}

/// Sending and receiving over Nostr relays (NIP-17 private messages).
abstract class MessagingService {
  ValueListenable<ConnectionStatus> get connectionStatus;

  /// Connects to relays and starts receiving. Safe to call more than once.
  Future<void> start();
  Future<void> stop();

  /// Stores the message as pending and sends it. Returns the message id.
  /// [replyTo] (26/11/2026): the message it answers (shown quoted).
  Future<String> sendText(String peerPubkey, String text, {String? replyTo});

  /// 26/11/2026: our emoji reaction to [messageId]; empty takes it back.
  Future<void> sendReaction(String peerPubkey, String messageId, String emoji);

  /// Sends a failed message again.
  Future<void> retry(String messageId);

  /// Module 2: sends the file message for an uploaded file. [draftId] is the
  /// draft created by [FileTransferService.sendFile]; it becomes a normal
  /// outgoing message (ticks, 30 s failure, retry). Returns the message id,
  /// or null when the draft was cancelled meanwhile.
  Future<String?> sendFile(
    String draftId,
    String peerPubkey,
    FileAttachment attachment,
    DateTime createdAt,
  );

  /// Module 2: ids of incoming file messages, right after they were saved
  /// (the file service then downloads them).
  Stream<String> get incomingFiles;

  /// Module 3: tells [peerPubkey] that the user scanned their QR code or
  /// confirmed their key ("đã xác nhận khoá"). Saved as a notice line with
  /// ticks and sent like a text (30 s failure, [retry]). Returns its id.
  /// Throws [ArgumentError] for an invalid key or the user's own key.
  Future<String> sendKeyConfirmation(String peerPubkey);

  /// Module 6: sends a friend request ("Kết bạn"), or accepts at once when
  /// [peerPubkey] already invited the user. Saved as a notice line and sent
  /// like a text. Does nothing when already friends or already invited.
  Future<void> sendFriendRequest(String peerPubkey);

  /// Module 6: accepts [peerPubkey]'s friend request ("Đồng ý"): from now on
  /// both can send each other files.
  Future<void> acceptFriendRequest(String peerPubkey);

  /// Module 6: declines [peerPubkey]'s friend request ("Từ chối").
  Future<void> declineFriendRequest(String peerPubkey);

  /// Module 6: ends the friendship with [peerPubkey] ("Huỷ kết bạn"), or
  /// takes back a request not answered yet. With [keepNotice] false (the
  /// chat is being deleted) no line is saved and it is sent once.
  Future<void> removeFriend(String peerPubkey, {bool keepNotice = true});

  /// The chat currently on screen, so no notification is shown for it and
  /// its unread counter stays at zero. Null when no chat is open.
  set openChat(String? peerPubkey);
}

/// App preferences stored on the phone.
abstract class SettingsService {
  ValueListenable<ThemeMode> get themeMode;
  Future<void> setThemeMode(ThemeMode mode);

  bool get onboardingCompleted;
  Future<void> setOnboardingCompleted(bool value);

  /// "Thông báo: Ẩn nội dung tin nhắn trên màn hình khoá". Default true.
  ValueListenable<bool> get hideNotificationContent;
  Future<void> setHideNotificationContent(bool value);

  /// "Chạy nền: Giữ kết nối relay khi đóng ứng dụng". Default true.
  ValueListenable<bool> get backgroundEnabled;
  Future<void> setBackgroundEnabled(bool value);

  /// Module 5: connect to relays through Tor ("Mạng Tor"). Only saves the
  /// choice; `RelayService.setUseTor` also reconnects.
  ValueListenable<bool> get useTor;
  Future<void> setUseTor(bool value);

  /// UI language: 'vi' (default) or 'en' ([AppLanguage]). The panic wipe
  /// sets it back to Vietnamese, like everything else.
  ValueListenable<String> get language;
  Future<void> setLanguage(String value);

  /// Module 10: colour theme (solid colour or gradient). Default Haha blue;
  /// the panic wipe sets it back.
  ValueListenable<ColorTheme> get colorTheme;
  Future<void> setColorTheme(ColorTheme theme);
}

/// Runtime permissions. Asked at first launch and checked at every launch.
abstract class PermissionService {
  /// Current state of every permission Haha needs. With [probeInternet]
  /// false the slow relay probe is skipped and internet is reported as
  /// available: startup only needs the runtime permissions.
  Future<PermissionSnapshot> check({bool probeInternet = true});

  /// Shows the system dialog for POST_NOTIFICATIONS (Android 13+). If the user
  /// blocked it for good, opens the app's notification settings instead.
  /// Returns true when granted.
  Future<bool> requestNotifications();

  /// Shows the system dialog "Allow Haha to always run in the background?"
  /// (ignore battery optimizations). Returns true when granted.
  Future<bool> requestIgnoreBatteryOptimizations();

  /// Opens the system battery optimization list (used by the battery guide).
  Future<void> openBatterySettings();

  /// Opens this app's page in system Settings.
  Future<void> openAppSettings();

  /// Tries to reach a relay to confirm the phone is online.
  Future<bool> checkInternet();
}

/// Foreground service that keeps the relay connection alive in background.
abstract class BackgroundService {
  Future<void> start();
  Future<void> stop();
  Future<bool> isRunning();

  /// Module 7: giữ CPU và Wi-Fi thức trong lúc một file đang được gửi/nhận
  /// thẳng với máy khác ([active] true), thả ra khi xong ([active] false).
  Future<void> setTransferActive(bool active);
}

/// Message notifications shown by Android.
abstract class NotificationService {
  /// Shows "new message" for [peerPubkey]. When content is hidden the body is
  /// "Bạn có tin nhắn mới" and the title is "Haha".
  Future<void> showIncomingMessage({
    required String peerPubkey,
    required String senderName,
    required String text,
    required bool hideContent,
  });

  Future<void> cancelForChat(String peerPubkey);
  Future<void> cancelAll();

  /// Peer pubkey of the notification that opened the app, if any (read once).
  Future<String?> takeLaunchChat();

  /// Peer pubkeys of notifications tapped while the app is already running.
  Stream<String> get taps;

  /// 26/11/2026: "Trả lời" / "Đã đọc" pressed on a notification.
  Stream<NotificationReply> get actions;

  /// Presses made while the app was starting (read once).
  Future<List<NotificationReply>> takePendingActions();

  /// Sends Android the texts it shows itself, in the app language.
  Future<void> applyNativeTexts();
}

/// 26/11/2026: a notification button: "Đã đọc" ([text] null) or "Trả lời".
class NotificationReply {
  const NotificationReply({required this.chatId, this.text});

  final String chatId;
  final String? text;

  bool get isMarkRead => text == null;
}

/// Panic wipe (tap the logo 3 times) and "Xoá toàn bộ dữ liệu" in Settings.
abstract class DataWipeService {
  /// Stops messaging, deletes the keys, the database and all preferences.
  /// After this the app shows the startup screens again.
  Future<void> wipeEverything();
}

/// Module 2 + 7: chia sẻ file, gửi THẲNG giữa hai máy khi cả hai app cùng
/// chạy (kể cả chạy nền), không qua dịch vụ lưu file trung gian nào.
///
/// Gửi (chỉ cho bạn bè, module 6): chọn file (đổi tên theo giờ chọn) -> mã
/// hoá trên máy bằng một khoá ngẫu nhiên -> gửi tin nhắn NIP-17 (kind 15) có
/// tên, kích thước, mã băm, hạn 72 giờ (KHÔNG có khoá) -> khi máy người nhận
/// mở Haha, hai máy nối thẳng bằng WebRTC, xác thực nhau bằng khoá Nostr rồi
/// chuyển khối mã hoá cùng khoá file qua kết nối đã mã hoá đầu cuối. Không
/// nối thẳng được thì thử lại sau, không đi đường vòng.
///
/// Nhận: tự nhận khối vào cache, kiểm tra SHA-256; ảnh được giải mã vào RAM
/// để xem trước ([imagePreview]); chỉ giải mã ra thư mục máy khi người dùng
/// bấm "Lưu file về máy".
abstract class FileTransferService {
  /// Tiến độ của các tin nhắn file đang mã hoá, nối thẳng, gửi/nhận, kiểm
  /// tra hoặc lưu, theo id tin nhắn. Tin nhắn không có trong bảng là không có
  /// việc gì chạy.
  ValueListenable<Map<String, FileProgress>> get progress;

  /// Module 7: vì sao một file chưa chuyển được (không nối thẳng được, chờ
  /// người dùng đồng ý khi Tor bật, bị ngắt giữa chừng), theo id tin nhắn.
  ValueListenable<Map<String, DirectTransferIssue>> get issues;

  /// Module 7: người dùng đồng ý gửi/nhận thẳng file [messageId] dù "Mạng
  /// Tor" đang bật (máy bên kia sẽ thấy địa chỉ IP). Chỉ có hiệu lực tới khi
  /// tắt app.
  Future<void> approveDirect(String messageId);

  /// Mở trình chọn file của Android. Null khi người dùng không chọn gì.
  Future<PickedFile?> pickFile();

  /// Bắt đầu gửi [file] cho [peerPubkey] và trả về id tạm của tin nhắn ngay
  /// (bong bóng "đang chuẩn bị" hiện liền). Mã hoá, gửi tin nhắn và chuyển
  /// thẳng chạy trong nền. Ném [FileTransferException] khi file lớn hơn
  /// 500 MB hoặc người nhận chưa là bạn bè.
  Future<String> sendFile(String peerPubkey, PickedFile file);

  /// Gửi lại một file bị lỗi lúc mã hoá ([FileState.uploadFailed]).
  /// Ném [FileTransferException] khi không thể (ví dụ không còn file gốc).
  Future<void> retryUpload(String draftId);

  /// "Huỷ gửi": dừng mã hoá và xoá tin nhắn chưa gửi đó.
  Future<void> cancelUpload(String draftId);

  /// Thử nhận lại một file bị lỗi (nhận khi máy người gửi mở Haha).
  Future<void> retryDownload(String messageId);

  /// "Lưu file về máy": giải mã khối đã nhận và lưu file gốc vào thư mục
  /// Download/Haha của điện thoại. Trả về nơi đã lưu (để báo cho người dùng).
  /// Ném [FileTransferException] khi không lưu được.
  Future<String> saveToDevice(String messageId);

  /// Ảnh xem trước của tin nhắn file [messageId]: giải mã khối đã có trong
  /// cache vào bộ nhớ RAM, không lưu ra thư mục nào. Null khi không phải ảnh
  /// xem trước được (`FileAttachment.isPreviewableImage`), chưa tải xong
  /// hoặc quá lớn. Ném [FileTransferException] khi khối không giải mã được.
  Future<Uint8List?> imagePreview(String messageId);

  /// 26/11/2026: a video or audio file ready to play: the blob is
  /// decrypted into a temporary file in the app's private cache (no other
  /// app can read it) and its path returned. [onProgress] follows the
  /// decryption (0..1). Null when the file is not playable or not received
  /// yet. Call [closeMedia] when the player closes; leftovers are deleted at
  /// the next start and by the panic wipe. Throws [FileTransferException]
  /// when the blob cannot be decrypted.
  Future<String?> openMedia(String messageId, {void Function(double fraction)? onProgress});

  /// Deletes the temporary file of [openMedia].
  Future<void> closeMedia(String path);

  /// Bắt đầu tự gửi/nhận thẳng các file đang chờ và dọn cache. Gọi nhiều lần
  /// không sao.
  Future<void> start();

  /// Dừng mọi việc đang chạy (khi xoá dữ liệu).
  Future<void> stop();
}

/// Module 3: mã QR của mình, quét mã QR của người khác và link
/// `haha://contact/<npub>` (xem `ContactLink`).
///
/// Mã QR chỉ chứa khoá công khai (trong link haha://), không có tên, tin
/// nhắn hay dữ liệu nào khác. Quét xong, Haha xác nhận khoá và báo cho người
/// kia ("... đã xác nhận khoá của bạn"), xem `AppActions.confirmContactKey`.
abstract class QrService {
  /// Quyền camera hiện tại, không hỏi người dùng.
  Future<CameraAccess> cameraAccess();

  /// Hiện hộp thoại xin quyền camera của Android (khi còn hỏi được) và trả
  /// về câu trả lời.
  Future<CameraAccess> requestCameraAccess();

  /// Khung camera đang quét, phủ kín chỗ được đặt. Gọi [onDetect] với nội
  /// dung của mỗi mã QR đọc được (có thể nhiều lần cho cùng một mã). Chỉ
  /// dựng khi đã có quyền camera. [errorBuilder] thay khung khi camera không
  /// mở được (máy không có camera, camera đang bận...).
  Widget buildCamera({required ValueChanged<String> onDetect, required WidgetBuilder errorBuilder});

  /// "Chọn ảnh mã QR từ thư viện": mở trình chọn ảnh rồi đọc các mã QR có
  /// trong ảnh. Null khi người dùng không chọn ảnh nào; danh sách rỗng khi
  /// ảnh không có mã QR. Ném [QrPlatformException] khi không đọc được ảnh.
  Future<List<String>?> scanImageFromGallery();

  /// "Lưu ảnh": lưu ảnh PNG [png] vào thư mục Pictures/Haha của điện thoại.
  /// Trả về nơi đã lưu để báo cho người dùng. Ném [QrPlatformException].
  Future<String> saveImage(Uint8List png, {required String fileName});

  /// "Chia sẻ": mở bảng chia sẻ của Android với ảnh [png] và đoạn chữ
  /// [text]. Ném [QrPlatformException] khi không mở được.
  Future<void> shareImage(Uint8List png, {required String fileName, required String text});

  /// Link haha:// được mở từ app khác (camera, Google Lens, trình duyệt...)
  /// trong lúc Haha đang chạy. Chưa kiểm tra: dùng `ContactLink.parse`.
  Stream<String> get openedLinks;

  /// Link haha:// đã mở Haha khi app chưa chạy (đọc một lần), hoặc null.
  Future<String?> takeLaunchLink();

  /// Xoá khẩn cấp: xoá ảnh mã QR đã lưu (Pictures/Haha) và các file tạm của
  /// màn mã QR.
  Future<void> deleteAll();
}

/// Module 5: Tor chạy ngay trong Haha (thư viện tor-android, không cần cài
/// Orbot). Khi bật, mọi kết nối tới relay đi qua Tor: relay chỉ thấy địa chỉ
/// của nút thoát Tor, không thấy địa chỉ IP của điện thoại.
abstract class TorService {
  ValueListenable<TorState> get state;

  /// Khởi động Tor (nếu chưa chạy) và chờ tới khi dùng được. Trả về cổng
  /// SOCKS trên 127.0.0.1. Ném lỗi khi Tor không chạy được trong thời gian
  /// chờ.
  Future<int> start();

  /// Dừng Tor (khi người dùng tắt Tor).
  Future<void> stop();

  /// Xoá khẩn cấp: dừng Tor và xoá dữ liệu của Tor trên máy.
  Future<void> deleteData();
}

/// Module 5: các relay Haha đang dùng, chỉ để xem. Haha tự chọn relay (5 relay
/// có sẵn và tới 15 relay nhanh tìm được từ nostr.watch mỗi tuần); người
/// dùng không thêm, bớt hay sửa được.
abstract class RelayService {
  /// Danh sách relay và trạng thái kết nối, cập nhật liên tục.
  ValueListenable<RelayOverview> get overview;

  /// Bật hoặc tắt Tor: lưu lựa chọn rồi kết nối lại mọi relay theo đường mới
  /// (khi đang nhắn tin).
  Future<void> setUseTor(bool value);

  /// Bước 1 của lần mở đầu, khi chọn Tor: khởi động Tor và chờ tới khi dùng
  /// được (thay cho việc thử kết nối thẳng tới relay). false khi chưa được
  /// sau [timeout].
  Future<bool> prepareTor({Duration timeout = const Duration(seconds: 90)});

  /// Module 8: thử relay [address] (người dùng gõ, có thể thiếu `wss://`)
  /// trước khi thêm, bằng đường đang dùng (thẳng hay Tor). Ném
  /// `RelayListException` khi địa chỉ sai, đã có, hoặc danh sách đã đủ
  /// `RelayLimits.maxUserRelays` relay.
  Future<RelayCheck> checkRelay(String address);

  /// Module 8: thêm relay [address] vào danh sách tự thêm: Haha kết nối tới
  /// ngay, và ghi relay này vào danh sách hộp thư (kind 10050) để người khác
  /// gửi tin cho mình tới đó. [check] là kết quả [checkRelay] (nếu có).
  Future<void> addUserRelay(String address, {RelayCheck? check});

  /// Module 8: bỏ relay tự thêm [url].
  Future<void> removeUserRelay(String url);

  /// 26/11/2026: measures the round trip to every relay the user added, on
  /// its open connection (the "Relay đang dùng" page calls it while open);
  /// [overview] then shows it as their latency.
  Future<void> pingUserRelays();
}

/// Module 9: tên và biểu tượng của Haha trên màn hình chính (Haha, Notepad,
/// Weather, Calendar, Recorder). Lựa chọn nằm trong Android (không trong
/// Isar), nên xoá khẩn cấp vẫn giữ biểu tượng ngụy trang.
abstract class AppIconService {
  /// Lựa chọn hiện tại; [load] đọc từ Android.
  ValueListenable<AppIcon> get current;

  Future<void> load();

  /// Đổi biểu tượng. Ném [StateError] (câu tiếng Việt) khi Android không
  /// đổi được.
  Future<void> setIcon(AppIcon icon);
}

/// Module 9: dùng khi không có Android (kiểm thử): luôn là Haha, không đổi
/// được.
class UnsupportedAppIconService implements AppIconService {
  const UnsupportedAppIconService();

  static final ValueNotifier<AppIcon> _haha = ValueNotifier<AppIcon>(AppIcon.haha);

  @override
  ValueListenable<AppIcon> get current => _haha;

  @override
  Future<void> load() async {}

  @override
  Future<void> setIcon(AppIcon icon) async {
    if (icon != AppIcon.haha) throw StateError(l10n.thisPhoneCannotChangeTheIcon);
  }
}
