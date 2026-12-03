import 'package:isar_community/isar.dart';

part 'blocked_user.g.dart';

/// Block system (19/11/2026): a person the user blocked. Kept apart from
/// [Contact] so a block outlives the chat: deleting the chat of a blocked
/// person (or never having one, when the key was blocked from "Người dùng
/// đã chặn" by pasting it) still keeps every message, file, friend request,
/// group invite, group message and file-transfer signal of that key out.
///
/// Like bitchat's `DataManager.blockedUsers` (a set of fingerprints kept in
/// the app's private storage), but per Nostr public key. The block is local
/// and silent: nothing is sent to the blocked person, who sees their
/// messages get one tick (a relay took them) and never two.
@collection
class BlockedUser {
  Id id = Isar.autoIncrement;

  /// Blind index of the public key (column "pubkey").
  @Name('pubkey')
  @Index(unique: true)
  late String pubkeyIndex;

  /// 28/11/2026: the fields below marked "sealed" are kept in
  /// [sealedCipher] (AES-GCM JSON under the at-rest key, see
  /// `sealed_rows.dart`); lookup columns hold a keyed hash (blind index), so
  /// a copy of the database file alone shows no key, id or name.
  List<byte>? sealedCipher;

  /// Sealed: 64-char lowercase hex public key.
  @ignore
  late String pubkey;

  /// Sealed: name shown when the user blocked them (local name, their
  /// nickname, or the anonymous name), so the list still names them after
  /// the chat is deleted.
  @ignore
  String? name;

  /// Written in clear before 28/11/2026 (read once by the migration).
  @Name('name')
  String? legacyName;

  late DateTime blockedAt;
}
