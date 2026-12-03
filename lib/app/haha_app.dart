import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart' show setAppColorTheme;
import '../core/theme/app_theme.dart';
import '../domain/color_theme.dart';
import '../domain/services.dart' show NotificationReply;
import '../features/account/account_page.dart';
import '../features/chats/chat_list_page.dart';
import '../features/chats/new_chat_page.dart';
import '../features/conversation/conversation_page.dart';
import '../features/conversation/media_player_page.dart';
import '../features/lock/lock_screen.dart';
import '../features/conversation/room_page.dart';
import '../features/onboarding/battery_guide_page.dart';
import '../features/onboarding/permission_recheck_page.dart';
import '../features/onboarding/permission_steps_page.dart';
import '../features/onboarding/startup_page.dart';
import '../features/qr/qr_link_handler.dart';
import '../features/qr/qr_page.dart';
import '../features/rooms/add_members_page.dart';
import '../features/rooms/join_room_page.dart';
import '../features/rooms/new_room_page.dart';
import '../features/rooms/room_share_page.dart';
import '../features/settings/about_settings_page.dart';
import '../features/settings/app_icon_page.dart';
import '../features/settings/color_theme_page.dart';
import '../features/settings/blocked_users_page.dart';
import '../features/settings/relays_page.dart';
import '../l10n/l10n.dart';
import 'app_actions.dart';
import 'app_routes.dart';
import 'app_scope.dart';

/// Root widget: themes, routes and the first screen.
class HahaApp extends StatefulWidget {
  const HahaApp({super.key, required this.services, required this.initialRoute});

  final AppServices services;

  /// From [resolveInitialRoute].
  final String initialRoute;

  /// Startup screens until onboarding is done, then the chat list, or the
  /// permission re-check (screen 29) when a permission was turned off.
  static Future<String> resolveInitialRoute(AppServices s) async {
    if (!s.settings.onboardingCompleted) {
      // A key without finished onboarding was left by a panic wipe that
      // could not delete it (onboarding saves the key just before it ends,
      // and the key is not used before): wipe again, or the old identity
      // and its messages would come back with the next onboarding.
      if (s.identity.hasIdentity) await _wipeQuietly(s);
      return AppRoutes.startup;
    }
    if (!s.identity.hasIdentity) {
      // The key is gone (for example the secure storage was reset by the
      // system): start again like a new install. The chats left in the
      // database belong to the lost identity and their text can no longer
      // be read, so they go too.
      await _wipeQuietly(s);
      await s.settings.setOnboardingCompleted(false);
      return AppRoutes.startup;
    }
    try {
      final permissions = await s.permissions.check(probeInternet: false);
      if (!permissions.allGranted) return AppRoutes.permissionRecheck;
    } catch (_) {
      // A failed check must not block the app.
    }
    return AppRoutes.chats;
  }

  static Future<void> _wipeQuietly(AppServices s) async {
    try {
      await s.wipe.wipeEverything();
    } catch (_) {
      // Best effort: the startup screens still come.
    }
  }

  /// Starts the relay connection (and the background service when allowed)
  /// once onboarding is done. Not awaited by callers: the UI shows at once.
  static Future<void> startMessaging(AppServices s) async {
    if (!s.settings.onboardingCompleted || !s.identity.hasIdentity) return;
    await s.messaging.start();
    // Module 2: auto-download of received files, cache clean-up.
    unawaited(s.files.start());
    await AppActions.startBackgroundIfAllowed(s);
  }

  @override
  State<HahaApp> createState() => _HahaAppState();
}

class _HahaAppState extends State<HahaApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<String>? _tapSub;

  /// 26/11/2026: "Trả lời" / "Đã đọc" pressed on a notification.
  StreamSubscription<NotificationReply>? _actionSub;

  /// Module 3: haha:// links opened from other apps while Haha runs.
  StreamSubscription<String>? _linkSub;
  bool _wasDetached = false;

  /// A notification was tapped (or a haha:// link opened) since the activity
  /// was last destroyed.
  bool _tappedSinceDetach = false;

  /// Runs while a destroyed activity may still be recreated at once.
  Timer? _recreateTimer;

  /// A new activity within this time after the old one was destroyed is a
  /// recreation (configuration change), not a new launch.
  static const Duration _recreateWindow = Duration(seconds: 2);

  AppServices get _s => widget.services;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tapSub = _s.notifications.taps.listen((peer) {
      _tappedSinceDetach = true;
      _openChatFromNotification(peer);
    });
    _linkSub = _s.qr.openedLinks.listen((link) {
      _tappedSinceDetach = true;
      _openLink(link);
    });
    _actionSub = _s.notifications.actions.listen(_onNotificationAction);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openLaunchChat());
    unawaited(_takePendingActions());
    unawaited(_s.notifications.applyNativeTexts().catchError((Object _) {}));
  }

  Future<void> _takePendingActions() async {
    try {
      for (final action in await _s.notifications.takePendingActions()) {
        await _onNotificationAction(action);
      }
    } catch (_) {}
  }

  /// 26/11/2026: "Trả lời" sends the text to that chat (private chat or
  /// group), "Đã đọc" clears its unread count; both remove the
  /// notification.
  Future<void> _onNotificationAction(NotificationReply action) async {
    final id = action.chatId;
    final isRoom = _s.rooms.isRoom(id);
    try {
      final text = action.text;
      if (text != null) {
        if (isRoom) {
          await _s.rooms.sendText(id, text);
        } else {
          await _s.messaging.sendText(id, text);
        }
      }
      if (isRoom) {
        await _s.rooms.markRead(id);
      } else {
        await _s.chats.markChatRead(id);
      }
    } catch (_) {
      // The notification stays; the user can open the chat.
      return;
    }
    await _s.notifications.cancelForChat(id);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tapSub?.cancel();
    _actionSub?.cancel();
    _linkSub?.cancel();
    _recreateTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The Dart side keeps running in background (cached engine), so a new
    // "launch" is the activity coming back after it was destroyed. Android
    // also destroys and recreates it at once for configuration changes the
    // manifest does not handle (wallpaper colors, bold text, SIM...): that
    // is not a launch and must keep the open chat.
    if (state == AppLifecycleState.detached) {
      _tappedSinceDetach = false;
      _recreateTimer?.cancel();
      _recreateTimer = Timer(_recreateWindow, () {
        _recreateTimer = null;
        _wasDetached = true;
      });
    } else if (state == AppLifecycleState.resumed) {
      if (_recreateTimer != null) {
        _recreateTimer!.cancel();
        _recreateTimer = null;
      } else if (_wasDetached) {
        _wasDetached = false;
        _recheckOnRelaunch();
      }
    }
  }

  Future<void> _recheckOnRelaunch() async {
    if (!_s.settings.onboardingCompleted || !_s.identity.hasIdentity) return;
    unawaited(_s.messaging.start());
    unawaited(_s.files.start());
    final launchPeer = await _takeLaunchChat();
    if (launchPeer != null) {
      _openChatFromNotification(launchPeer);
      return;
    }
    // Opened by a haha:// link (QR code scanned with another app).
    final launchLink = await _takeLaunchLink();
    if (launchLink != null) {
      _openLink(launchLink);
      return;
    }
    // Opened by a tapped notification (the new activity passed it before
    // resuming): its chat is on screen and stays there, as above.
    if (_tappedSinceDetach) return;
    try {
      final permissions = await _s.permissions.check(probeInternet: false);
      if (!permissions.allGranted) {
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.permissionRecheck,
          (_) => false,
        );
      }
    } catch (_) {}
  }

  Future<String?> _takeLaunchChat() async {
    try {
      return await _s.notifications.takeLaunchChat();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _takeLaunchLink() async {
    try {
      return await _s.qr.takeLaunchLink();
    } catch (_) {
      return null;
    }
  }

  Future<void> _openLaunchChat() async {
    if (widget.initialRoute != AppRoutes.chats) return;
    final peer = await _takeLaunchChat();
    if (peer != null) {
      _openChatFromNotification(peer);
      return;
    }
    final link = await _takeLaunchLink();
    if (link != null) _openLink(link);
  }

  /// Module 3: a haha:// link (from a QR code scanned with the phone's camera
  /// or another app). Shows the "Kết nối" sheet (or a short message) on top
  /// of the current screen, like a code read by Haha's own scanner.
  void _openLink(String link) {
    if (!_s.settings.onboardingCompleted || !_s.identity.hasIdentity) return;
    final context = _navigatorKey.currentState?.overlay?.context;
    if (context == null) return;
    unawaited(openScannedText(context, link));
  }

  /// Shows the chat of a tapped notification on top of the chat list.
  /// Module 4: the notification of a group or channel opens that room.
  void _openChatFromNotification(String peer) {
    if (!_s.settings.onboardingCompleted || !_s.identity.hasIdentity) return;
    final isRoom = _s.rooms.isRoom(peer);
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.chats, (_) => false);
    navigator.pushNamed(isRoom ? AppRoutes.room : AppRoutes.conversation, arguments: peer);
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final Widget page;
    switch (settings.name) {
      case AppRoutes.startup:
        page = const StartupPage();
      case AppRoutes.permissions:
        page = const PermissionStepsPage();
      case AppRoutes.permissionRecheck:
        page = const PermissionRecheckPage();
      case AppRoutes.batteryGuide:
        page = const BatteryGuidePage();
      case AppRoutes.chats:
        page = const ChatListPage();
      case AppRoutes.newChat:
        page = const NewChatPage();
      case AppRoutes.conversation:
        final peer = settings.arguments;
        if (peer is! String) return null;
        page = ConversationPage(peerPubkey: peer);
      case AppRoutes.account:
        page = const AccountPage();
      case AppRoutes.about:
        page = const AboutSettingsPage(initialTab: 0);
      case AppRoutes.settings:
        page = const AboutSettingsPage(initialTab: 1);
      case AppRoutes.newGroup:
        page = const NewRoomPage(kind: NewRoomKind.group);
      case AppRoutes.newChannel:
        page = const NewRoomPage(kind: NewRoomKind.channel);
      case AppRoutes.addMembers:
        final args = settings.arguments;
        page = AddMembersPage(args: args is AddMembersArgs ? args : const AddMembersArgs());
      case AppRoutes.joinGroup:
        final code = settings.arguments;
        page = JoinRoomPage(kind: JoinRoomKind.group, initialCode: code is String ? code : null);
      case AppRoutes.followChannel:
        final code = settings.arguments;
        page = JoinRoomPage(kind: JoinRoomKind.channel, initialCode: code is String ? code : null);
      case AppRoutes.groupKey:
      case AppRoutes.channelQr:
        final args = settings.arguments;
        if (args is String) {
          page = RoomSharePage(roomId: args);
        } else if (args is RoomShareArgs) {
          page = RoomSharePage(roomId: args.roomId, fromRoom: args.fromRoom);
        } else {
          return null;
        }
      case AppRoutes.room:
        final roomId = settings.arguments;
        if (roomId is! String) return null;
        page = RoomPage(roomId: roomId);
      case AppRoutes.relays:
        page = const RelaysPage();
      case AppRoutes.appIcon:
        page = const AppIconPage();
      case AppRoutes.colorTheme:
        page = const ColorThemePage();
      case AppRoutes.blockedUsers:
        page = const BlockedUsersPage();
      case AppRoutes.mediaPlayer:
        final args = settings.arguments;
        if (args is! MediaPlayerArgs) return null;
        page = MediaPlayerPage(args: args);
      case AppRoutes.qr:
        final args = settings.arguments;
        // Returns the scanned text in QrPageArgs.returnResult mode, so callers
        // can use pushNamed<String>.
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (_) => QrPage(args: args is QrPageArgs ? args : const QrPageArgs()),
        );
      default:
        return null;
    }
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: _s,
      child: ValueListenableBuilder<String>(
        valueListenable: _s.settings.language,
        builder: (context, language, _) {
          final locale = AppLanguage.resolve(language);
          if (locale.languageCode != currentAppLocale.languageCode) {
            setAppLocale(locale);
            unawaited(_s.notifications.applyNativeTexts().catchError((Object _) {}));
            // Texts read through `l10n` outside of a dependency on the
            // Localizations widget are refreshed by rebuilding every element
            // once (routes and their state stay).
            _rebuildAllAfterFrame();
          }
          return ValueListenableBuilder<ColorTheme>(
            valueListenable: _s.settings.colorTheme,
            builder: (context, colorTheme, _) {
              // Module 10: colours read through AppColors outside of a
              // dependency on the Theme are refreshed like texts are.
              if (setAppColorTheme(colorTheme)) {
                _rebuildAllAfterFrame();
                // The notification icon tint follows the theme too.
                unawaited(_s.notifications.applyNativeTexts().catchError((Object _) {}));
              }
              return _themedApp(locale);
            },
          );
        },
      ),
    );
  }

  void _rebuildAllAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final root = _navigatorKey.currentContext;
      if (root != null) _rebuildAll(root as Element);
    });
  }

  Widget _themedApp(Locale locale) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _s.settings.themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Haha',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // 26/11/2026: the app lock covers every screen.
        builder: (context, child) => AppLockGate(
          lock: _s.lock,
          lockAtStart: _s.settings.onboardingCompleted,
          // Three taps on the lock screen's logo: wipe at once (its
          // question would open under the lock screen).
          onPanic: () {
            final navigatorContext = _navigatorKey.currentContext;
            if (navigatorContext != null) {
              unawaited(AppActions.panicWipe(navigatorContext, confirm: false));
            }
          },
          child: child ?? const SizedBox.shrink(),
        ),
        initialRoute: widget.initialRoute,
        onGenerateRoute: _onGenerateRoute,
        onGenerateInitialRoutes: (name) => <Route<dynamic>>[
          _onGenerateRoute(RouteSettings(name: name)) ??
              _onGenerateRoute(const RouteSettings(name: AppRoutes.startup))!,
        ],
      ),
    );
  }
}

/// Marks [element] and everything under it for a rebuild (language change).
void _rebuildAll(Element element) {
  element.markNeedsBuild();
  element.visitChildren(_rebuildAll);
}
