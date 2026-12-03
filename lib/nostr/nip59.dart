import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'crypto/haha_cipher.dart';
import 'keys.dart';
import 'kinds.dart';
import 'nostr_event.dart';

/// NIP-59 gift wrap as used by NIP-17 private messages, in HaHa's own
/// variant (19/11/2026, modelled on bitchat's Nostr DMs):
/// rumor (unsigned) -> seal (kind 13, signed by sender) ->
/// gift wrap (kind 1059, signed by a one-time key, "p" tag = recipient).
///
/// What HaHa changes against plain NIP-59 / NIP-17:
/// - **Cipher**: seal and wrap contents are encrypted with [HahaCipher]
///   (XChaCha20-Poly1305, HaHa key derivation, bitchat block padding)
///   instead of NIP-44, so only HaHa apps can open a HaHa wrap, and HaHa
///   does not open wraps of other Nostr apps either.
/// - **Timestamps**: seal and wrap `created_at` are the real time moved
///   back by a random 0-24 h ([maxTimestampShiftSeconds]), each drawn on
///   its own (bitchat: `randomizeTimestampUpToPast`, 0-22 h). The rumor
///   keeps the real time, which only the recipient sees.
/// - **Expiry (NIP-40)**: every stored wrap carries
///   `["expiration", created_at + 72 h]` ([lifetimeSeconds]), so relays
///   that support NIP-40 drop it and clients ignore it afterwards. The
///   expiry is derived from the randomised `created_at`, not from the real
///   time: an expiry of "real time + 72 h" would print the real send time
///   on the outside of the wrap and undo the randomisation. A wrap
///   therefore lives 48-72 h after it was really sent, never longer.
/// - **Delete on receipt (NIP-09)**: only the author of an event (here the
///   one-time key) may ask a relay to delete it, and the recipient never
///   had that key. With [shareWrapKey] the one-time secret key is put in
///   the seal's tags (`["haha_wrap_key", <hex>]`), encrypted for the
///   recipient only. Once the recipient has saved the message it signs a
///   kind-5 deletion with that key ([deletionFor]) and relays remove the
///   wrap at once. The key signs nothing else: it was made for this one
///   wrap. Group wraps (recipient = the group key, read by every member)
///   must not share it, or the first member to read a message would delete
///   it for everyone else.
class GiftWrap {
  GiftWrap._();

  /// Largest rumor JSON (UTF-8 bytes) that still fits: the seal around it
  /// must itself stay within [HahaCipher.maxPlaintextBytes], and relays
  /// limit the size of an event.
  static const int maxRumorJsonBytes = 40960;

  /// Seal and wrap timestamps are now minus 0..24 hours (user request of
  /// 19/11/2026; before: 0..2 days).
  static const int maxTimestampShiftSeconds = 24 * 60 * 60;

  /// NIP-40 lifetime of a stored wrap, counted from its (randomised)
  /// `created_at`: 72 hours. Also HaHa's receive window: a wrap older than
  /// this is not read any more (`MessagingEngine.receiveWindow`).
  static const int lifetimeSeconds = 72 * 60 * 60;

  /// Seal tag carrying the wrap's one-time secret key (see the class doc).
  static const String wrapKeyTag = 'haha_wrap_key';

  /// NIP-40 tag name.
  static const String expirationTag = 'expiration';

  static final Random _secureRandom = Random.secure();

  /// True when [rumor] is small enough for [wrap].
  static bool fitsInWrap(NostrEvent rumor) =>
      utf8.encode(jsonEncode(rumor.toJson())).length <= maxRumorJsonBytes;

  /// Wraps [rumor] (whose pubkey must be [sender]'s) for [recipientPubkey].
  /// Throws [ArgumentError] when the rumor is signed, has another author, a
  /// wrong id, is larger than [maxRumorJsonBytes], or when [recipientPubkey]
  /// is not a valid key. [now] is only for tests.
  ///
  /// [shareWrapKey]: put the one-time key in the seal so the recipient can
  /// delete the wrap from the relays once read (private chats: true; groups:
  /// false, see the class doc). [expires]: add the NIP-40 expiration tag.
  ///
  /// Module 7: [kind] [NostrKinds.ephemeralGiftWrap] makes a wrap relays
  /// pass on without storing it (signaling for direct file transfers). Such
  /// a wrap keeps the real time ([randomizeTimestamps] false): it is never
  /// stored, and relays drop ephemeral events that look old. It needs no
  /// expiry and no deletion either.
  static NostrEvent wrap({
    required NostrEvent rumor,
    required NostrKeyPair sender,
    required String recipientPubkey,
    DateTime? now,
    int kind = NostrKinds.giftWrap,
    bool randomizeTimestamps = true,
    bool shareWrapKey = true,
    bool expires = true,
    NostrKeyPair? oneTimeKey,
  }) {
    if (kind != NostrKinds.giftWrap && kind != NostrKinds.ephemeralGiftWrap) {
      throw ArgumentError('Unsupported gift wrap kind $kind');
    }
    if (rumor.sig != null) throw ArgumentError('A rumor must not be signed');
    if (rumor.pubkey != sender.publicKeyHex) {
      throw ArgumentError('Rumor pubkey must be the sender public key');
    }
    if (!rumor.verify()) throw ArgumentError('Rumor id does not match its content');
    if (!isValidPublicKeyHex(recipientPubkey)) throw ArgumentError('Invalid recipient public key');
    final rumorJson = jsonEncode(rumor.toJson());
    if (utf8.encode(rumorJson).length > maxRumorJsonBytes) {
      throw ArgumentError('Rumor is too large to be gift-wrapped');
    }
    final nowSeconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final stored = kind == NostrKinds.giftWrap;

    // Made first: its secret may go inside the seal. 28/11/2026: or given by
    // the caller, who keeps it to delete the wrap later (groups).
    final oneTime = oneTimeKey ?? NostrKeyPair.generate();
    final seal = NostrEvent.signed(
      keys: sender,
      kind: NostrKinds.seal,
      tags: <List<String>>[
        if (shareWrapKey && stored) <String>[wrapKeyTag, oneTime.privateKeyHex],
      ],
      content: HahaCipher.encrypt(
        rumorJson,
        HahaCipher.conversationKey(sender.privateKeyHex, recipientPubkey),
      ),
      createdAt: randomizeTimestamps ? _randomPast(nowSeconds) : nowSeconds,
    );

    final wrapCreatedAt = randomizeTimestamps ? _randomPast(nowSeconds) : nowSeconds;
    return NostrEvent.signed(
      keys: oneTime,
      kind: kind,
      tags: <List<String>>[
        <String>['p', recipientPubkey],
        if (expires && stored) <String>[expirationTag, '${wrapCreatedAt + lifetimeSeconds}'],
      ],
      content: HahaCipher.encrypt(
        jsonEncode(seal.toJson()),
        HahaCipher.conversationKey(oneTime.privateKeyHex, recipientPubkey),
      ),
      createdAt: wrapCreatedAt,
    );
  }

  /// Opens a gift wrap addressed to [recipient]. Verifies the wrap and seal
  /// signatures, that the seal is kind 13 and that the rumor's pubkey equals
  /// the seal's pubkey (otherwise someone is impersonating the sender).
  /// Throws [FormatException] for anything invalid, including a wrap made
  /// with standard NIP-44 by another Nostr app. A signature found on the
  /// rumor is dropped (rumors are unsigned by definition). [wrapVerified]
  /// skips the wrap signature check when the caller has just done it.
  /// Module 7: [kind] is the expected wrap kind (1059, or 21059 for the
  /// ephemeral signaling wraps).
  static UnwrappedRumor unwrap(
    NostrEvent giftWrap,
    NostrKeyPair recipient, {
    bool wrapVerified = false,
    int kind = NostrKinds.giftWrap,
  }) {
    try {
      if (giftWrap.kind != kind) {
        throw FormatException('Not a gift wrap (kind $kind)');
      }
      if (!wrapVerified && (giftWrap.sig == null || !giftWrap.verify())) {
        throw const FormatException('Invalid gift wrap signature');
      }
      final seal = _open(giftWrap, recipient);
      if (seal.kind != NostrKinds.seal) throw const FormatException('Not a seal (kind 13)');
      if (seal.sig == null || !seal.verify()) throw const FormatException('Invalid seal signature');

      final opened = _open(seal, recipient);
      final rumor = NostrEvent(
        id: opened.id,
        pubkey: opened.pubkey,
        createdAt: opened.createdAt,
        kind: opened.kind,
        tags: opened.tags,
        content: opened.content,
      );
      if (rumor.pubkey != seal.pubkey) {
        throw const FormatException('Rumor author differs from the seal signer');
      }
      if (!rumor.verify()) throw const FormatException('Rumor id does not match its content');
      return UnwrappedRumor(
        rumor: rumor,
        senderPubkey: seal.pubkey,
        wrapKey: _sharedWrapKey(seal, giftWrap),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid gift wrap');
    }
  }

  /// 28/11/2026: the general form of [wrap]. The seal (kind 13, signed by
  /// [sender]) carries [sealPlaintext] encrypted for [recipientIdentity]
  /// (for private chats a Double Ratchet message, `ratchet.dart`); the wrap
  /// is encrypted for, and its `p` tag names, [address]: the recipient's
  /// receive key for us that day, or their npub for a first message.
  static NostrEvent sealAndWrap({
    required String sealPlaintext,
    required NostrKeyPair sender,
    required String recipientIdentity,
    required String address,
    DateTime? now,
    int kind = NostrKinds.giftWrap,
    bool randomizeTimestamps = true,
    bool shareWrapKey = true,
    bool expires = true,
  }) {
    if (kind != NostrKinds.giftWrap && kind != NostrKinds.ephemeralGiftWrap) {
      throw ArgumentError('Unsupported gift wrap kind $kind');
    }
    if (!isValidPublicKeyHex(recipientIdentity) || !isValidPublicKeyHex(address)) {
      throw ArgumentError('Invalid recipient public key');
    }
    final nowSeconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final stored = kind == NostrKinds.giftWrap;
    final oneTime = NostrKeyPair.generate();
    final seal = NostrEvent.signed(
      keys: sender,
      kind: NostrKinds.seal,
      tags: <List<String>>[
        if (shareWrapKey && stored) <String>[wrapKeyTag, oneTime.privateKeyHex],
      ],
      content: HahaCipher.encrypt(
        sealPlaintext,
        HahaCipher.conversationKey(sender.privateKeyHex, recipientIdentity),
      ),
      createdAt: randomizeTimestamps ? _randomPast(nowSeconds) : nowSeconds,
    );
    final wrapCreatedAt = randomizeTimestamps ? _randomPast(nowSeconds) : nowSeconds;
    return NostrEvent.signed(
      keys: oneTime,
      kind: kind,
      tags: <List<String>>[
        <String>['p', address],
        if (expires && stored) <String>[expirationTag, '${wrapCreatedAt + lifetimeSeconds}'],
      ],
      content: HahaCipher.encrypt(
        jsonEncode(seal.toJson()),
        HahaCipher.conversationKey(oneTime.privateKeyHex, address),
      ),
      createdAt: wrapCreatedAt,
    );
  }

  /// 28/11/2026: opens a wrap made by [sealAndWrap]: the wrap layer with
  /// [addressKey] (the key its `p` tag names), the seal with [identity].
  /// Checks both signatures. Returns the seal's signer, its plaintext and
  /// the shared one-time wrap key. Throws [FormatException] otherwise.
  static OpenedSeal openSeal(
    NostrEvent giftWrap, {
    required NostrKeyPair addressKey,
    required NostrKeyPair identity,
    bool wrapVerified = false,
    int kind = NostrKinds.giftWrap,
  }) {
    try {
      if (giftWrap.kind != kind) throw FormatException('Not a gift wrap (kind $kind)');
      if (!wrapVerified && (giftWrap.sig == null || !giftWrap.verify())) {
        throw const FormatException('Invalid gift wrap signature');
      }
      final seal = _open(giftWrap, addressKey);
      if (seal.kind != NostrKinds.seal) throw const FormatException('Not a seal (kind 13)');
      if (seal.sig == null || !seal.verify()) throw const FormatException('Invalid seal signature');
      final Uint8List key;
      try {
        key = HahaCipher.conversationKey(identity.privateKeyHex, seal.pubkey);
      } on ArgumentError {
        throw const FormatException('Invalid public key');
      }
      return OpenedSeal(
        sender: seal.pubkey,
        plaintext: HahaCipher.decrypt(seal.content, key),
        wrapKey: _sharedWrapKey(seal, giftWrap),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid gift wrap');
    }
  }

  /// NIP-40: the expiration time of [event] (unix seconds), or null when it
  /// has no valid expiration tag.
  static int? expirationOf(NostrEvent event) {
    final raw = event.tagValue(expirationTag);
    if (raw == null) return null;
    final value = int.tryParse(raw.trim());
    return value == null || value <= 0 ? null : value;
  }

  /// NIP-09 deletion request for [giftWrap], signed by its one-time key
  /// [wrapKey] (from [UnwrappedRumor.wrapKey]): kind 5, `["e", wrap id]`,
  /// `["k", "1059"]`, empty content. It expires with the wrap (a relay has
  /// nothing to remember once the wrap itself is gone). Throws
  /// [ArgumentError] when [wrapKey] is not the wrap's author.
  static NostrEvent deletionFor(NostrEvent giftWrap, NostrKeyPair wrapKey, {DateTime? now}) {
    if (wrapKey.publicKeyHex != giftWrap.pubkey) {
      throw ArgumentError('Only the wrap author can delete it');
    }
    final nowSeconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final expiration = expirationOf(giftWrap);
    return NostrEvent.signed(
      keys: wrapKey,
      kind: NostrKinds.deletion,
      tags: <List<String>>[
        <String>['e', giftWrap.id],
        <String>['k', '${giftWrap.kind}'],
        if (expiration != null && expiration > nowSeconds) <String>[expirationTag, '$expiration'],
      ],
      content: '',
      createdAt: nowSeconds,
    );
  }

  /// The one-time key from the seal's [wrapKeyTag], only when it really is
  /// the key that signed [giftWrap] (anything else is ignored: a sender
  /// cannot make us sign a deletion for someone else's event).
  static NostrKeyPair? _sharedWrapKey(NostrEvent seal, NostrEvent giftWrap) {
    final hex = seal.tagValue(wrapKeyTag);
    if (hex == null) return null;
    try {
      final keys = NostrKeyPair.fromPrivateKey(hex.trim().toLowerCase());
      return keys.publicKeyHex == giftWrap.pubkey ? keys : null;
    } catch (_) {
      return null;
    }
  }

  /// Decrypts the HaHa-cipher content of [outer] and parses the inner event.
  static NostrEvent _open(NostrEvent outer, NostrKeyPair recipient) {
    final Uint8List key;
    try {
      key = HahaCipher.conversationKey(recipient.privateKeyHex, outer.pubkey);
    } on ArgumentError {
      throw const FormatException('Invalid public key');
    }
    final decoded = jsonDecode(HahaCipher.decrypt(outer.content, key));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Encrypted content is not an event');
    }
    return NostrEvent.fromJson(decoded);
  }

  static int _randomPast(int nowSeconds) =>
      nowSeconds - _secureRandom.nextInt(maxTimestampShiftSeconds + 1);
}

class UnwrappedRumor {
  const UnwrappedRumor({required this.rumor, required this.senderPubkey, this.wrapKey});

  final NostrEvent rumor;

  /// Pubkey that signed the seal (the real sender).
  final String senderPubkey;

  /// The wrap's one-time key when the sender shared it (private chats), so
  /// the recipient can ask the relays to delete the wrap
  /// ([GiftWrap.deletionFor]). Null for group wraps and signaling.
  final NostrKeyPair? wrapKey;
}

/// What [GiftWrap.openSeal] returns.
class OpenedSeal {
  const OpenedSeal({required this.sender, required this.plaintext, this.wrapKey});

  /// Pubkey that signed the seal (the real sender).
  final String sender;

  /// The seal's decrypted content.
  final String plaintext;

  /// The wrap's one-time key when the sender shared it.
  final NostrKeyPair? wrapKey;
}
