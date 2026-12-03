import 'package:isar_community/isar.dart';

import '../repositories/identity_repository.dart';
import '../repositories/settings_repository.dart';
import 'at_rest_cipher.dart';
import 'isar_database.dart';
import 'secure_key_store.dart';

/// Deletes everything Haha keeps on the phone (panic wipe and "Xoá toàn bộ
/// dữ liệu"): the database rows, both secrets and the in-memory state.
class LocalDataWiper {
  LocalDataWiper({
    required this._isar,
    required this._keys,
    required this._cipher,
    required this._settings,
    required this._identity,
    this._deleteFileCache,
    this._deleteSavedFiles,
    this._deleteQrFiles,
    this._deleteTorData,
    this._resetRelays,
    this._resetAppIcon,
  });

  final Isar _isar;
  final SecureKeyStore _keys;
  final AtRestCipher _cipher;
  final SettingsRepository _settings;
  final IdentityRepository _identity;

  /// Module 2: deletes the folder of encrypted file blobs (cache).
  final Future<void> Function()? _deleteFileCache;

  /// Module 2: deletes the decrypted files Haha saved to Download/Haha.
  final Future<void> Function()? _deleteSavedFiles;

  /// Module 3: deletes the QR images saved to Pictures/Haha and the QR temp
  /// files (shared image, copies of scanned pictures).
  final Future<void> Function()? _deleteQrFiles;

  /// Module 5: stops Tor and deletes its data folder (relay list of the Tor
  /// network, guard nodes).
  final Future<void> Function()? _deleteTorData;

  /// Module 5: drops the relays found from nostr.watch kept in memory.
  final Future<void> Function()? _resetRelays;

  /// Module 9 (28/11/2026): puts the Haha name and icon back on the home
  /// screen, so the wiped phone looks like a new install.
  final Future<void> Function()? _resetAppIcon;

  /// Runs every step even when one fails, then rethrows the first error.
  /// A new at-rest key replaces the old one, so ciphertext that may remain
  /// in free pages of the database file can no longer be decrypted, and the
  /// free pages are overwritten last (they still hold public keys and
  /// names).
  Future<void> wipeAll() async {
    Object? firstError;
    StackTrace? firstStack;
    Future<void> step(Future<void> Function() run) async {
      try {
        await run();
      } catch (error, stack) {
        firstError ??= error;
        firstStack ??= stack;
      }
    }

    await step(() => IsarDatabase.clearAll(_isar));
    await step(_keys.deleteAll);
    await step(() async {
      try {
        _cipher.replaceKey(await _keys.createNewAtRestKey());
      } catch (_) {
        // Not saved: still drop the old key for the rest of this session.
        _cipher.replaceKey(SecureKeyStore.randomAtRestKey());
        rethrow;
      }
    });
    await step(_settings.resetToDefaults);
    await step(_identity.forget);
    final deleteFileCache = _deleteFileCache;
    if (deleteFileCache != null) await step(deleteFileCache);
    final deleteSavedFiles = _deleteSavedFiles;
    if (deleteSavedFiles != null) await step(deleteSavedFiles);
    final deleteQrFiles = _deleteQrFiles;
    if (deleteQrFiles != null) await step(deleteQrFiles);
    final deleteTorData = _deleteTorData;
    if (deleteTorData != null) await step(deleteTorData);
    final resetRelays = _resetRelays;
    if (resetRelays != null) await step(resetRelays);
    final resetAppIcon = _resetAppIcon;
    if (resetAppIcon != null) await step(resetAppIcon);
    await step(() => IsarDatabase.overwriteFreePages(_isar));

    final error = firstError;
    if (error != null) Error.throwWithStackTrace(error, firstStack!);
  }
}
