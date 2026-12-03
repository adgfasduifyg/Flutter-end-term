import 'dart:io';
import 'dart:math';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/blocked_user.dart';
import '../models/contact.dart';
import '../models/crypto_state.dart';
import '../models/processed_event.dart';
import '../models/room.dart';
import '../models/room_message.dart';
import '../models/stored_message.dart';
import 'at_rest_cipher.dart';
import 'sealed_rows.dart';

/// Opens the on-phone database and gives access to the single settings row.
class IsarDatabase {
  IsarDatabase._();

  static const List<CollectionSchema<dynamic>> schemas = <CollectionSchema<dynamic>>[
    ContactSchema,
    StoredMessageSchema,
    ProcessedEventSchema,
    AppSettingsSchema,
    // Module 4: groups and channels.
    RoomSchema,
    RoomMessageRowSchema,
    // Block system: blocked keys, kept even when their chat is deleted.
    // Cleared with everything else by [clearAll] (panic wipe).
    BlockedUserSchema,
    // 28/11/2026: prekeys and Double Ratchet sessions (encrypted).
    CryptoStateSchema,
  ];

  /// Id of the only [AppSettings] row.
  static const int settingsId = 0;

  /// Opens (or returns the already open) database. [directory] defaults to
  /// the app support folder (`/data/data/<app>/files`, never backed up).
  ///
  /// The file is compacted at launch when it is mostly free space (after a
  /// wipe or many deletions), so freed pages do not linger in it.
  static Future<Isar> open({String? directory, String name = 'haha'}) async {
    final dir = directory ?? (await getApplicationSupportDirectory()).path;
    final existing = Isar.getInstance(name);
    if (existing != null && existing.isOpen && existing.directory == dir) return existing;
    return Isar.open(
      schemas,
      directory: dir,
      name: name,
      inspector: false,
      compactOnLaunch: const CompactCondition(minRatio: 2),
    );
  }

  /// The settings row, or the defaults when it was never written.
  static Future<AppSettings> readSettings(Isar isar) async {
    return await isar.appSettings.get(settingsId) ?? AppSettings();
  }

  /// Reads the settings row inside a write transaction, applies [change] and
  /// saves it, so concurrent writers of other fields are not overwritten.
  /// Returns false when nothing was saved because of a wipe (see
  /// [writeUnlessWiped]).
  static Future<bool> updateSettings(Isar isar, void Function(AppSettings) change) {
    return writeUnlessWiped(isar, () async {
      final settings = await isar.appSettings.get(settingsId) ?? AppSettings();
      change(settings);
      settings.id = settingsId;
      await isar.appSettings.put(settings);
      return true;
    }, skipped: false);
  }

  /// Number of [clearAll] calls per open database.
  static final Expando<int> _wipes = Expando<int>('wipes');

  /// Runs [change] in a write transaction, unless [clearAll] was called
  /// after this call: then nothing is written and [skipped] is returned.
  /// Isar does not start waiting write transactions in call order, so
  /// without this a save asked for just before a wipe (an incoming message
  /// still being stored) could run after it and bring data back.
  static Future<T> writeUnlessWiped<T>(
    Isar isar,
    Future<T> Function() change, {
    required T skipped,
  }) {
    final wipes = _wipes[isar] ?? 0;
    return isar.writeTxn(() async {
      if ((_wipes[isar] ?? 0) != wipes) return skipped;
      return change();
    });
  }

  /// Block system: true when [pubkey] is blocked, either in the blocklist
  /// ([BlockedUser], which outlives a deleted chat) or by the older
  /// `Contact.isBlocked` flag (contacts blocked before the blocklist
  /// existed). Used by the messaging and room stores, so a blocked key's
  /// messages, files, friend requests, invites, group messages and transfer
  /// signals are all dropped.
  static Future<bool> isBlocked(Isar isar, AtRestCipher cipher, String pubkey) async {
    final key = pubkey.trim().toLowerCase();
    if (await isar.blockedUsers.hasPubkey(cipher, key)) return true;
    final index = cipher.pubkeyIndex(key);
    return (await isar.contacts.getByPubkeyIndex(index))?.isBlocked ?? false;
  }

  /// 28/11/2026: the sealed private settings (nickname, relay list, PIN
  /// hash).
  static Future<PrivateSettings> readPrivate(Isar isar, AtRestCipher cipher) async =>
      PrivateSettings.of(await readSettings(isar), cipher);

  /// Changes the sealed private settings in one write (see [updateSettings]).
  static Future<bool> updatePrivate(
    Isar isar,
    AtRestCipher cipher,
    void Function(PrivateSettings) change,
  ) {
    return updateSettings(isar, (s) {
      final private = PrivateSettings.of(s, cipher);
      change(private);
      private.writeTo(s, cipher);
    });
  }

  /// Deletes every row of every collection. Writes asked for before this
  /// call and not started yet are dropped (see [writeUnlessWiped]).
  static Future<void> clearAll(Isar isar) {
    _wipes[isar] = (_wipes[isar] ?? 0) + 1;
    return isar.writeTxn(() => isar.clear());
  }

  /// Length of the text of one filler row written by [overwriteFreePages].
  static const int _fillerTextLength = 400;

  /// File bytes one filler row takes (about): its text is stored twice, in
  /// the row and in the unique index on [ProcessedEvent.eventId].
  static const int _fillerRowBytes = 750;

  /// Filler rows written per transaction: the storage engine reuses pages
  /// freed by earlier transactions, so many small ones fill the free pages
  /// without making the file grow.
  static const int _fillerBatch = 2000;

  /// Deleted rows stay readable in the free pages of the file (public keys,
  /// names, timestamps) until the next launch compacts it. This fills the
  /// free pages with filler rows and deletes them again, twice (a page that
  /// a reader still used during the first round is reused in the second),
  /// so nothing of the old rows is left in the file. Covers the whole file
  /// size, so pages freed long before (a deleted chat) are overwritten too.
  /// Each round writes a bit more than the file size, in small transactions:
  /// enough to reach every free page without making the file grow at every
  /// wipe.
  static Future<void> overwriteFreePages(Isar isar) async {
    var bytes = await isar.getSize(includeIndexes: true, includeLinks: true);
    final directory = isar.directory;
    if (directory != null) {
      final file = File('$directory/${isar.name}.isar');
      if (file.existsSync()) bytes = max(bytes, file.lengthSync());
    }
    final rows = bytes ~/ _fillerRowBytes + 150;
    final filler = 'x' * _fillerTextLength;
    // Old enough to be pruned at the next launch if the app dies meanwhile.
    final processedAt = DateTime.fromMillisecondsSinceEpoch(0);
    for (var round = 0; round < 2; round++) {
      final ids = <int>[];
      for (var start = 0; start < rows; start += _fillerBatch) {
        final end = min(start + _fillerBatch, rows);
        await isar.writeTxn(() async {
          ids.addAll(
            await isar.processedEvents.putAll(<ProcessedEvent>[
              for (var i = start; i < end; i++)
                ProcessedEvent()
                  ..eventId = '~wipe-$round-$i-$filler'
                  ..processedAt = processedAt,
            ]),
          );
        });
      }
      await isar.writeTxn(() => isar.processedEvents.deleteAll(ids));
    }
  }
}
