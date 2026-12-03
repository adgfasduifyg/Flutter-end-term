import 'package:flutter/widgets.dart';

import '../domain/app_lock.dart';
import '../domain/room_service.dart';
import '../domain/services.dart';

/// All services the UI needs, created once in `bootstrap.dart`.
class AppServices {
  const AppServices({
    required this.identity,
    required this.chats,
    required this.messaging,
    required this.settings,
    required this.permissions,
    required this.background,
    required this.notifications,
    required this.wipe,
    required this.files,
    required this.qr,
    required this.rooms,
    required this.relays,
    this.appIcon = const UnsupportedAppIconService(),
    this.lock = const DisabledAppLockService(),
  });

  final IdentityService identity;
  final ChatRepository chats;
  final MessagingService messaging;
  final SettingsService settings;
  final PermissionService permissions;
  final BackgroundService background;
  final NotificationService notifications;
  final DataWipeService wipe;

  /// Module 2 + 7: sending and receiving files directly between two phones
  /// (friends only, module 6).
  final FileTransferService files;

  /// Module 3: own QR code, QR scanner and haha:// links.
  final QrService qr;

  /// Module 4: private groups and public channels.
  final RoomService rooms;

  /// Module 5: relays in use and the Tor choice; module 8: relays the user
  /// adds.
  final RelayService relays;

  /// Module 9: the name and icon on the home screen.
  final AppIconService appIcon;

  /// 26/11/2026: app lock (PIN / biometric) and screenshot block.
  final AppLockService lock;
}

/// Gives every screen access to [AppServices]: `AppScope.of(context).chats`.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found above this widget');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
