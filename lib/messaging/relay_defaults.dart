/// Relays Haha always uses. They are also published as our NIP-17 inbox
/// relay list (kind 10050): every Haha user is connected to them, so two
/// Haha users always share these relays, whatever else each one found.
/// Module 5: up to 15 more relays are found every week from nostr.watch
/// (`lib/relays/relay_manager.dart`) and shown on the "Relay đang dùng"
/// screen. Module 8: the user may add up to 10 relays of their own; those
/// come first in the kind 10050, before these.
class RelayDefaults {
  RelayDefaults._();

  /// Checked from the user's PC on 2026-10-30. Two earlier entries were
  /// replaced: relay.0xchat.com no longer exists, and relay.damus.io did not
  /// answer ordinary requests (no EOSE in 15 s), refused to serve kind 1059
  /// without NIP-42 AUTH and then failed every AUTH ("relay needs serviceUrl
  /// to be configured"), so gift-wrapped messages could not be read there.
  /// The replacements answered in under 1000 ms, take events from anyone
  /// and store them (strfry).
  static const List<String> relays = <String>[
    'wss://nostr.bitcoiner.social',
    'wss://nos.lol',
    'wss://relay.primal.net',
    'wss://offchain.pub',
    'wss://nostr.mom',
  ];

  /// Module 5: free public relays measured (and used only when fast enough)
  /// when nostr.watch cannot be reached. On 2026-10-30 relay.nostr.bg no
  /// longer existed and nostr.einundzwanzig.space only took its members'
  /// events, so both were removed; relay.ditto.pub passed the same checks.
  static const List<String> backupRelays = <String>[
    'wss://relay.snort.social',
    'wss://nostr.oxtr.dev',
    'wss://relay.nostr.net',
    'wss://nostr-pub.wellorder.net',
    'wss://relay.ditto.pub',
  ];
}
