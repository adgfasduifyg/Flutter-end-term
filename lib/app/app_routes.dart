import '../domain/file_models.dart';

/// Named routes. Pages are attached in `haha_app.dart`, so features do not
/// import each other.
class AppRoutes {
  AppRoutes._();

  /// Screens 01-04: startup slides. Shown until onboarding is completed.
  static const String startup = '/startup';

  /// Screens 05-07: Internet, notifications, background steps.
  static const String permissions = '/permissions';

  /// Screen 29: shown at launch when a permission was turned off.
  static const String permissionRecheck = '/permission-recheck';

  /// Screen 30: how to turn off battery optimization.
  static const String batteryGuide = '/battery-guide';

  /// Screen 08: chat list (home once onboarding is done).
  static const String chats = '/chats';

  /// Start a chat by pasting an npub.
  static const String newChat = '/new-chat';

  /// Screen 15. Argument: peer public key hex (String).
  static const String conversation = '/conversation';

  /// Screen 17.
  static const String account = '/account';

  /// Screens 20-21 (About tab selected).
  static const String about = '/about';

  /// Screens 22-23 (Settings tab selected).
  static const String settings = '/settings';

  /// Module 3, screens 18-19 "Mã QR của tôi" / "Quét mã". Argument:
  /// [QrPageArgs] (optional; default: the "Mã của tôi" tab).
  static const String qr = '/qr';

  /// Module 5: "Relay đang dùng" (the relays Haha chose; module 8: plus the
  /// user's own).
  static const String relays = '/relays';

  /// Module 9: "Biểu tượng ứng dụng" (name and icon on the home screen).
  static const String appIcon = '/app-icon';

  /// Module 10: "Màu giao diện" (solid colour or gradient).
  static const String colorTheme = '/color-theme';

  /// Block system: "Người dùng đã chặn" (list, unblock, block a key).
  static const String blockedUsers = '/blocked-users';

  // --- Module 4: private groups and public channels ---

  /// Screen 10 "Nhóm mới".
  static const String newGroup = '/new-group';

  /// Screen 11 "Thêm thành viên". Argument: [AddMembersArgs]. Pops with the
  /// chosen public keys (`List<String>`) when no group is given.
  static const String addMembers = '/add-members';

  /// Screen 12 "Khoá nhóm". Argument: group id (String) right after
  /// creating it, or [RoomShareArgs].
  static const String groupKey = '/group-key';

  /// Screen 13 "Tham gia nhóm". Optional argument: a scanned key or link.
  static const String joinGroup = '/join-group';

  /// Screens 14, 26 and 28: a group or channel. Argument: its id (String).
  static const String room = '/room';

  /// Screen 24 "Kênh mới".
  static const String newChannel = '/new-channel';

  /// Screen 25 "Mã QR kênh". Argument: channel id (String) right after
  /// creating it, or [RoomShareArgs].
  static const String channelQr = '/channel-qr';

  /// Screen 27 "Theo dõi kênh". Optional argument: a scanned code or link.
  static const String followChannel = '/follow-channel';

  /// 26/11/2026: video / audio player. Argument: [MediaPlayerArgs].
  static const String mediaPlayer = '/media-player';
}

/// Argument of [AppRoutes.mediaPlayer].
class MediaPlayerArgs {
  const MediaPlayerArgs({required this.messageId, required this.fileName, required this.kind});

  final String messageId;
  final String fileName;
  final MediaKind kind;
}

/// Argument of [AppRoutes.addMembers].
class AddMembersArgs {
  const AddMembersArgs({this.roomId, this.groupName, this.selected = const <String>[]});

  /// The group to invite to. Null while creating a group: the page then
  /// returns the chosen keys instead of inviting.
  final String? roomId;
  final String? groupName;

  /// Keys already chosen (shown checked).
  final List<String> selected;
}

/// Argument of [AppRoutes.groupKey] and [AppRoutes.channelQr].
class RoomShareArgs {
  const RoomShareArgs(this.roomId, {this.fromRoom = false});

  final String roomId;

  /// Opened from the group or channel itself: no "Vào nhóm" button, back
  /// returns to it.
  final bool fromRoom;
}

/// Arguments of [AppRoutes.qr]. Here rather than in the QR feature so any
/// screen can open the scanner without importing another feature.
class QrPageArgs {
  const QrPageArgs({this.tab = myCodeTab, this.returnResult = false});

  static const int myCodeTab = 0;
  static const int scanTab = 1;

  /// Tab shown first: [myCodeTab] ("Mã của tôi") or [scanTab] ("Quét mã").
  final int tab;

  /// Only scan, then return the text of the first code read to the caller
  /// with `Navigator.pop<String>` (no "Kết nối" sheet). For screens that need
  /// to read some other QR code, such as a group code; the page then shows
  /// only the scan tab:
  ///
  ///     final raw = await Navigator.pushNamed<String>(context, AppRoutes.qr,
  ///         arguments: const QrPageArgs(tab: QrPageArgs.scanTab, returnResult: true));
  final bool returnResult;
}
