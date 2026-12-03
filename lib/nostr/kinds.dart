/// Nostr event kinds used by Haha.
class NostrKinds {
  NostrKinds._();

  /// NIP-09 deletion request. HaHa signs one with a gift wrap's one-time key
  /// right after it saved the message inside, so relays delete the wrap at
  /// once instead of keeping it until its NIP-40 expiry (see
  /// `GiftWrap.deletionFor`). Tags: ["e", <wrap id>], ["k", "1059"].
  static const int deletion = 5;

  /// NIP-25 reaction (26/11/2026): inside a gift wrap (private chats and
  /// groups), content = the emoji, `["e", <message id>]`. An empty content
  /// takes the reaction back.
  static const int reaction = 7;

  /// NIP-59 seal: the signed, encrypted rumor.
  static const int seal = 13;

  /// NIP-17 private chat message (always an unsigned rumor inside a seal).
  static const int chatMessage = 14;

  /// NIP-17 file message (module 2): like [chatMessage], but the content is
  /// the download link of an encrypted file. Haha's tags are described in
  /// `lib/messaging/file_message_codec.dart`.
  static const int fileMessage = 15;

  /// NIP-59 gift wrap, signed by a throwaway key, addressed with a "p" tag.
  static const int giftWrap = 1059;

  /// NIP-17 list of relays where the user wants to receive private messages.
  static const int dmRelayList = 10050;

  /// NIP-42 relay authentication.
  static const int clientAuth = 22242;

  // 1814 was the Haha delivery receipt (removed 28/11/2026, no read
  // receipts any more). Do not reuse it.

  /// Module 3: Haha key confirmation, "I scanned your QR code / confirmed your
  /// key". It only ever travels as an unsigned rumor inside
  /// a gift wrap. Tags: ["p", <the person whose key was confirmed>] and the
  /// sender's ["haha_name", ...]; empty content. It is sent and stored like a
  /// text message (ticks, 30 s failure, retry) and shown as a line in the chat.
  static const int hahaKeyConfirmation = 1815;

  /// Module 6: Haha friend request ("kết bạn"). Like [hahaKeyConfirmation]
  /// it only ever travels as an unsigned rumor inside a gift wrap, is stored
  /// and sent like a text (ticks, retry) and shown as a line in the chat.
  /// Tags: ["p", <the person invited>] and the sender's ["haha_name", ...].
  static const int hahaFriendRequest = 1816;

  /// Module 6: accepts a friend request. Only counts when the receiver had
  /// sent a request to the sender: nobody becomes a friend by themselves.
  static const int hahaFriendAccept = 1817;

  /// Module 6: ends a friendship, or takes back a request not answered yet.
  static const int hahaFriendRemove = 1818;

  /// Module 6: declines a friend request.
  static const int hahaFriendDecline = 1819;

  /// Module 7 (direct file transfer): signaling for a WebRTC connection
  /// between two Haha apps ("ready", offer, answer, "bye"). The rumor is
  /// gift-wrapped like a private message, but in an [ephemeralGiftWrap]
  /// that relays pass on without storing it. Content: JSON, see
  /// `lib/p2p/p2p_signal.dart`.
  static const int hahaFileSignal = 1822;

  /// Module 7: gift wrap of an ephemeral kind (20000-29999: relays forward
  /// it to the subscribers online right now and never store it). Same
  /// number as [relayWriteCheck]: the relay probe checks exactly that our
  /// relays accept this kind from anyone.
  static const int ephemeralGiftWrap = 21059;

  /// Module 5: NIP-66 relay monitor announcement (published by nostr.watch
  /// monitors): check frequency, checks and timeouts.
  static const int relayMonitorAnnouncement = 10166;

  /// Module 5: NIP-66 relay discovery event, one per relay and monitor
  /// ("d" = relay URL, "rtt-open"/"rtt-read" in ms, requirements, NIP-11).
  static const int relayDiscovery = 30166;

  /// Module 5: ephemeral event (relays pass it on but do not store it) sent
  /// by the relay probe, signed by a one-time key, to check that a relay
  /// accepts events from anyone (not only its members or paying users).
  static const int relayWriteCheck = ephemeralGiftWrap;
}

/// Tag carrying the sender's Haha nickname inside an encrypted kind-14 rumor.
const String hahaNameTag = 'haha_name';
