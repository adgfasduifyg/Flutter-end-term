import 'package:isar_community/isar.dart';

part 'crypto_state.g.dart';

/// 28/11/2026: secret protocol state kept by the messaging engine: our
/// prekeys, the Double Ratchet sessions with each contact, the contacts'
/// published prekey bundles and which session is in use.
///
/// Nothing is readable without the at-rest key: [handle] is a keyed hash
/// (HMAC-SHA256 under a key derived from the at-rest key) of the logical
/// key, so it does not show which contact a row belongs to, and [data] is
/// the AES-256-GCM encrypted `{key, value}` JSON. [group] is the clear
/// logical prefix (for example "session"), only used to list rows.
@collection
class CryptoState {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String handle;

  @Index()
  late String group;

  late List<int> data;
}
