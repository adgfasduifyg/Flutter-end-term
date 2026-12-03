import '../domain/services.dart';

/// Panic wipe: stops everything that may still write or show data, then
/// deletes the keys, the database and the preferences.
class DataWipeServiceImpl implements DataWipeService {
  DataWipeServiceImpl({
    required this.messaging,
    required this.background,
    required this.notifications,
    required this.wipeLocalData,
    this.files,
  });

  final MessagingService messaging;
  final BackgroundService background;
  final NotificationService notifications;

  /// Module 2: stopped first so no download or upload writes files during
  /// the wipe (null in older tests).
  final FileTransferService? files;

  /// Deletes the Isar data, the secrets and resets in-memory state
  /// (`LocalDataWiper.wipeAll` in the app).
  final Future<void> Function() wipeLocalData;

  @override
  Future<void> wipeEverything() async {
    // Each step is best effort: the local data must be deleted even if the
    // relay connection or a platform call fails.
    final files = this.files;
    if (files != null) await _quietly(files.stop);
    await _quietly(messaging.stop);
    // Again: a launch that was still starting messaging starts the file
    // service when that start ends.
    if (files != null) await _quietly(files.stop);
    await _quietly(background.stop);
    await _quietly(notifications.cancelAll);
    try {
      await wipeLocalData();
    } finally {
      // A message handled just before messaging stopped may have posted its
      // notification meanwhile.
      await _quietly(notifications.cancelAll);
    }
  }

  static Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } catch (_) {}
  }
}
