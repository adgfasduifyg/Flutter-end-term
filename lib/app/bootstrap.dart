import 'dart:async';

import 'package:isar_community/isar.dart';

import '../core/utils/display_name.dart';
import '../data/local/sealed_rows.dart';
import '../data/local/at_rest_cipher.dart';
import '../data/local/isar_database.dart';
import '../data/local/local_data_wiper.dart';
import '../data/local/secure_key_store.dart';
import '../data/repositories/identity_repository.dart';
import '../data/repositories/isar_chat_repository.dart';
import '../data/repositories/isar_message_store.dart';
import '../data/repositories/isar_room_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/services.dart';
import '../files/file_platform.dart';
import '../messaging/relay_defaults.dart';
import '../p2p/peer_link.dart';
import '../p2p/webrtc_peer_link.dart';
import '../platform/android_bridge.dart';
import '../platform/android_file_platform.dart';
import '../platform/android_qr_platform.dart';
import '../platform/android_tor_platform.dart';
import '../relays/nostr_watch.dart';
import '../relays/relay_manager.dart';
import '../services/app_icon_service_impl.dart';
import '../services/background_service_impl.dart';
import '../services/data_wipe_service_impl.dart';
import '../services/file_transfer_service_impl.dart';
import '../services/messaging_service_impl.dart';
import '../services/notification_service_impl.dart';
import '../services/permission_service_impl.dart';
import '../services/qr_service_impl.dart';
import '../services/relay_service_impl.dart';
import '../services/room_service_impl.dart';
import '../services/tor_service_impl.dart';
import '../services/app_lock_service_impl.dart';
import '../domain/app_icon.dart';
import '../domain/app_lock.dart';
import 'app_scope.dart';

/// Opens the database and secure storage and creates every concrete service.
/// Kept short: it runs on every cold start (target: app usable within 5 s).
Future<AppServices> bootstrap() async {
  final isar = await IsarDatabase.open();
  final bridge = AndroidBridge();
  final notifications = NotificationServiceImpl(bridge: bridge);
  return createAppServices(
    isar: isar,
    keyStore: SecureKeyStore(FlutterSecretStore()),
    notifications: notifications,
    background: BackgroundServiceImpl(bridge: bridge),
    permissions: PermissionServiceImpl(bridge: bridge),
    filePlatform: AndroidFilePlatform(),
    qr: QrServiceImpl(platform: AndroidQrPlatform()),
    tor: TorServiceImpl(platform: AndroidTorPlatform()),
    appIcon: AppIconServiceImpl(bridge),
    lockFor: (settings) {
      final lock = AppLockServiceImpl(settings: settings, bridge: bridge);
      // No reply from a notification while the app lock is on.
      notifications.replyAllowed = () => !lock.lockEnabled.value;
      return lock;
    },
  );
}

/// Wires every service on top of an open database and the secret store.
/// [bootstrap] passes the Android implementations; end-to-end tests pass a
/// test database, an in-memory secret store, fakes for the Android services
/// and a local relay, so they run exactly this wiring. Module 2: tests also
/// pass a Dart [filePlatform]. Module 7: [peerLinks] makes the direct
/// connections between two phones (WebRTC; tests pass an in-memory pair).
/// Module 3: [qr] is the QR code service (a fake in tests).
/// Module 5: [tor] runs Tor (a fake in tests); [relays] are the built-in
/// relays, [backupRelays] and [nostrWatch] are used by the weekly relay
/// update (tests pass local relays).
Future<AppServices> createAppServices({
  required Isar isar,
  required SecureKeyStore keyStore,
  required NotificationService notifications,
  required BackgroundService background,
  required PermissionService permissions,
  required FilePlatform filePlatform,
  required QrService qr,
  required TorService tor,
  PeerLinkFactory? peerLinks,
  AppIconService appIcon = const UnsupportedAppIconService(),
  AppLockService Function(SettingsRepository settings)? lockFor,
  List<String> relays = RelayDefaults.relays,
  List<String> backupRelays = RelayDefaults.backupRelays,
  NostrWatchSource? nostrWatch,
}) async {
  final cipher = AtRestCipher(await keyStore.loadOrCreateAtRestKey());
  // 28/11/2026: rows written before the database was sealed (clear keys,
  // ids, names) are converted once; afterwards this is a few empty reads.
  if (await sealLegacyRows(isar, cipher) > 0) {
    // The clear copies of the converted rows are left in free pages.
    await IsarDatabase.overwriteFreePages(isar);
  }
  // Module 9: which home screen icon is on (one quick call to Android).
  unawaited(appIcon.load().catchError((Object _) {}));

  final settings = await SettingsRepository.load(isar, cipher);
  final identity = await IdentityRepository.load(keys: keyStore, isar: isar, cipher: cipher);
  final store = IsarMessageStore(isar, cipher);
  final chats = IsarChatRepository(isar, cipher);
  unawaited(store.pruneProcessedEvents().catchError((Object _) {}));

  // Module 5: relays chosen by Haha (5 built-in + up to 15 found every week
  // from nostr.watch), optionally through Tor. Module 8: plus up to 10 relays
  // the user adds (they take the place of found ones, 20 in all).
  final relayService = RelayServiceImpl(
    manager: RelayManager(
      store: settings,
      builtIn: relays,
      backup: backupRelays,
      source: nostrWatch,
    ),
    tor: tor,
    settings: settings,
  );
  await relayService.load();
  // Module 5: with Tor on, the Internet check never connects to a relay directly.
  if (permissions is PermissionServiceImpl) {
    permissions.directProbeAllowed = () => !settings.useTor.value;
  }

  final messaging = MessagingServiceImpl(
    store: store,
    loadKeys: () async => identity.keyPair,
    nickname: identity.nickname,
    notifications: notifications,
    hideNotificationContent: settings.hideNotificationContent,
    resolveDisplayName: (peer) async {
      final contact = await chats.watchContact(peer).first;
      return contact?.displayName ?? anonNameFor(peer);
    },
    relays: relays,
    network: relayService,
  );
  relayService.attach(messaging);

  // Module 2 + 7: file sharing, only between friends (module 6). The
  // encrypted blob goes DIRECTLY to the other phone while both apps run
  // (WebRTC data channel, end-to-end encrypted with the Nostr keys); the
  // signalling goes through the relays in ephemeral gift wraps. With Tor on
  // (module 5), Haha asks before each direct transfer.
  final files = FileTransferServiceImpl(
    store: store,
    messaging: messaging,
    signals: messaging,
    links: peerLinks ?? const WebRtcPeerLinkFactory(),
    platform: filePlatform,
    loadKeys: () async => identity.keyPair,
    useTor: settings.useTor,
    onTransferActive: (active) => unawaited(background.setTransferActive(active)),
  );

  // Module 4: private groups and public channels (same relay connections).
  final rooms = RoomServiceImpl(
    repository: IsarRoomRepository(isar, cipher, me: () => identity.publicKeyHex),
    messaging: messaging,
    notifications: notifications,
    hideNotificationContent: settings.hideNotificationContent,
    nickname: identity.nickname,
  );

  final wiper = LocalDataWiper(
    isar: isar,
    keys: keyStore,
    cipher: cipher,
    settings: settings,
    identity: identity,
    deleteFileCache: () => FileTransferServiceImpl.deleteBlobDirectory(filePlatform),
    // Files the user saved with "Lưu file về máy" are deleted too (Download/Haha).
    deleteSavedFiles: filePlatform.deleteSavedFiles,
    // Module 3: QR images saved with "Lưu ảnh" (Pictures/Haha) and temp files.
    deleteQrFiles: qr.deleteAll,
    // Module 5: Tor's data folder, and the relay list kept in memory.
    deleteTorData: tor.deleteData,
    resetRelays: () async => relayService.reset(),
    // 28/11/2026: the wipe leaves Haha as newly installed, icon included.
    resetAppIcon: () async {
      if (appIcon.current.value != AppIcon.haha) await appIcon.setIcon(AppIcon.haha);
    },
  );

  return AppServices(
    identity: identity,
    chats: chats,
    messaging: messaging,
    settings: settings,
    permissions: permissions,
    background: background,
    notifications: notifications,
    wipe: DataWipeServiceImpl(
      messaging: messaging,
      background: background,
      notifications: notifications,
      files: files,
      wipeLocalData: wiper.wipeAll,
    ),
    files: files,
    qr: qr,
    rooms: rooms,
    relays: relayService,
    appIcon: appIcon,
    lock: lockFor?.call(settings) ?? const DisabledAppLockService(),
  );
}
