import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'crypto/hex.dart';
import 'crypto/schnorr.dart';
import 'keys.dart';

/// A NIP-01 event. A rumor (NIP-59) is an event with an id but no signature.
class NostrEvent {
  NostrEvent({
    required this.id,
    required this.pubkey,
    required this.createdAt,
    required this.kind,
    required this.tags,
    required this.content,
    this.sig,
  });

  final String id;
  final String pubkey;

  /// Unix seconds.
  final int createdAt;
  final int kind;
  final List<List<String>> tags;
  final String content;

  /// Null for rumors.
  final String? sig;

  /// sha256 of the NIP-01 serialization [0,pubkey,created_at,kind,tags,content].
  /// Dart's [jsonEncode] escapes exactly like NIP-01 (and JSON.stringify):
  /// \n \" \\ \r \t \b \f, other control characters as \u00XX, nothing else.
  static String computeId({
    required String pubkey,
    required int createdAt,
    required int kind,
    required List<List<String>> tags,
    required String content,
  }) {
    final serialized = jsonEncode(<Object>[0, pubkey, createdAt, kind, tags, content]);
    return sha256.convert(utf8.encode(serialized)).toString();
  }

  /// Builds and signs (BIP-340 Schnorr) an event with [keys].
  factory NostrEvent.signed({
    required NostrKeyPair keys,
    required int kind,
    required List<List<String>> tags,
    required String content,
    required int createdAt,
  }) {
    final frozenTags = _freezeTags(tags);
    final id = computeId(
      pubkey: keys.publicKeyHex,
      createdAt: createdAt,
      kind: kind,
      tags: frozenTags,
      content: content,
    );
    final sig = Schnorr.sign(Hex.decode(id), Hex.decode(keys.privateKeyHex));
    return NostrEvent(
      id: id,
      pubkey: keys.publicKeyHex,
      createdAt: createdAt,
      kind: kind,
      tags: frozenTags,
      content: content,
      sig: Hex.encode(sig),
    );
  }

  /// Builds an unsigned rumor (id computed, no sig).
  factory NostrEvent.rumor({
    required String pubkey,
    required int kind,
    required List<List<String>> tags,
    required String content,
    required int createdAt,
  }) {
    final frozenTags = _freezeTags(tags);
    return NostrEvent(
      id: computeId(
        pubkey: pubkey,
        createdAt: createdAt,
        kind: kind,
        tags: frozenTags,
        content: content,
      ),
      pubkey: pubkey,
      createdAt: createdAt,
      kind: kind,
      tags: frozenTags,
      content: content,
    );
  }

  /// Checks that [id] matches the content and, if [sig] is set, the signature.
  /// Also requires lowercase hex fields and a pubkey on the curve.
  /// Returns false (never throws) for malformed events.
  bool verify() {
    try {
      if (!Hex.isLowercase(id, 64) || !Hex.isLowercase(pubkey, 64)) return false;
      final expected = computeId(
        pubkey: pubkey,
        createdAt: createdAt,
        kind: kind,
        tags: tags,
        content: content,
      );
      if (expected != id) return false;
      final signature = sig;
      if (signature == null) return isValidPublicKeyHex(pubkey);
      if (!Hex.isLowercase(signature, 128)) return false;
      return Schnorr.verify(Hex.decode(id), Hex.decode(pubkey), Hex.decode(signature));
    } catch (_) {
      return false;
    }
  }

  /// Like [verify] but without the (costly) signature check: true when the
  /// hex fields are well formed and [id] matches the content.
  bool hasValidId() {
    try {
      if (!Hex.isLowercase(id, 64) || !Hex.isLowercase(pubkey, 64)) return false;
      final signature = sig;
      if (signature != null && !Hex.isLowercase(signature, 128)) return false;
      return computeId(
            pubkey: pubkey,
            createdAt: createdAt,
            kind: kind,
            tags: tags,
            content: content,
          ) ==
          id;
    } catch (_) {
      return false;
    }
  }

  /// First value of the first tag named [name], e.g. tagValue('p').
  /// Tags without a value are skipped.
  String? tagValue(String name) {
    for (final tag in tags) {
      if (tag.length >= 2 && tag[0] == name) return tag[1];
    }
    return null;
  }

  /// All first values of tags named [name].
  List<String> tagValues(String name) => <String>[
    for (final tag in tags)
      if (tag.length >= 2 && tag[0] == name) tag[1],
  ];

  /// NIP-01 JSON object; "sig" is left out for rumors.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'pubkey': pubkey,
    'created_at': createdAt,
    'kind': kind,
    'tags': <List<String>>[for (final tag in tags) List<String>.of(tag)],
    'content': content,
    if (sig != null) 'sig': sig,
  };

  /// Throws [FormatException] when fields are missing or have wrong types.
  /// Values are not checked here (see [verify]).
  factory NostrEvent.fromJson(Map<String, dynamic> json) {
    String string(String key) {
      final value = json[key];
      if (value is! String) throw FormatException('Event field "$key" must be a string');
      return value;
    }

    int integer(String key) {
      final value = json[key];
      if (value is! int) throw FormatException('Event field "$key" must be an integer');
      return value;
    }

    final rawTags = json['tags'];
    if (rawTags is! List) throw const FormatException('Event field "tags" must be a list');
    final tags = <List<String>>[];
    for (final rawTag in rawTags) {
      if (rawTag is! List) throw const FormatException('Each event tag must be a list');
      final tag = <String>[];
      for (final item in rawTag) {
        if (item is! String) throw const FormatException('Event tag items must be strings');
        tag.add(item);
      }
      tags.add(List<String>.unmodifiable(tag));
    }

    final sig = json['sig'];
    if (sig != null && sig is! String) {
      throw const FormatException('Event field "sig" must be a string');
    }

    return NostrEvent(
      id: string('id'),
      pubkey: string('pubkey'),
      createdAt: integer('created_at'),
      kind: integer('kind'),
      tags: List<List<String>>.unmodifiable(tags),
      content: string('content'),
      sig: sig as String?,
    );
  }

  /// Copy that later changes to the caller's lists cannot alter.
  static List<List<String>> _freezeTags(List<List<String>> tags) => List<List<String>>.unmodifiable(
    <List<String>>[for (final tag in tags) List<String>.unmodifiable(tag)],
  );
}
