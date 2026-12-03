import 'dart:async';
import 'dart:convert';

import 'package:isar_community/isar.dart';

import '../../core/utils/display_name.dart';
import '../../domain/chat_models.dart';
import '../../domain/file_models.dart';
import '../../domain/services.dart';
import '../../nostr/keys.dart';
import '../../nostr/nip19.dart';
import '../local/at_rest_cipher.dart';
import '../local/isar_database.dart';
import '../local/sealed_rows.dart';
import '../models/blocked_user.dart';
import '../models/contact.dart';
import '../models/stored_message.dart';
import 'isar_message_store.dart';
import '../../l10n/l10n.dart';

/// Shown instead of a message whose stored text cannot be decrypted.
String get undecryptableMessageText => l10n.couldNotDecryptThisMessage;

/// [ChatRepository] backed by Isar. Streams re-read the data on every
/// change of the watched collection or query; each stream keeps the texts
/// it already decrypted, so a change only decrypts what is new.
class IsarChatRepository implements ChatRepository {
  IsarChatRepository(this._isar, this._cipher, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final Isar _isar;
  final AtRestCipher _cipher;
  final DateTime Function() _now;

  @override
  Stream<List<ChatSummary>> watchChats() {
    final previews = _TextCache(_cipher);
    return _watch(
      () => _isar.contacts.watchLazy(fireImmediately: true),
      (cancelled) => _loadChats(previews, cancelled),
    );
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String peerPubkey) {
    // The composite index (peerPubkey, createdAt) gives oldest first; equal
    // times keep storage order.
    // The lookup column is a blind index under the at-rest key: the query
    // is built again if the key was replaced (a wipe).
    Query<StoredMessage>? built;
    var builtFor = -1;
    Query<StoredMessage> query() {
      if (built == null || builtFor != _cipher.keyVersion) {
        builtFor = _cipher.keyVersion;
        built = _isar.storedMessages
            .where()
            .peerIndexEqualToAnyCreatedAt(_cipher.pubkeyIndex(peerPubkey))
            .build();
      }
      return built!;
    }

    final texts = _TextCache(_cipher);
    // Module 2: file details (JSON) of file messages, cached the same way.
    final files = _TextCache(_cipher);
    return _watch(() => query().watchLazy(fireImmediately: true), (cancelled) async {
      final messages = await openSliced(
        await query().findAll(),
        (m) => m.openWith(_cipher, knownPeer: peerPubkey),
        cancelled,
      );
      if (cancelled()) return const <ChatMessage>[];
      final decrypted = await texts.decryptAll(
        messages,
        (m) => m.id,
        (m) => m.contentCipher,
        cancelled,
      );
      if (cancelled()) return const <ChatMessage>[];
      final fileJson = await files.decryptAll(
        messages,
        (m) => m.id,
        (m) => m.fileCipher,
        cancelled,
      );
      if (cancelled()) return const <ChatMessage>[];
      final list = <ChatMessage>[
        for (var i = 0; i < messages.length; i++)
          _toChatMessage(messages[i], decrypted[i]!, fileJson[i]),
      ];
      return _withRepliesAndReactions(peerPubkey, messages, list);
    });
  }

  /// 26/11/2026: the quoted message of each reply (from the same chat) and
  /// the reactions of each message.
  Future<List<ChatMessage>> _withRepliesAndReactions(
    String peerPubkey,
    List<StoredMessage> rows,
    List<ChatMessage> list,
  ) async {
    final hasReply = rows.any((m) => m.replyTo != null);
    final hasReactions = rows.any((m) => m.reactionsCipher != null);
    if (!hasReply && !hasReactions) return list;
    final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
    final peerName = displayNameFor(
      publicKeyHex: peerPubkey,
      localName: contact?.localName,
      peerNickname: contact?.peerNickname,
    );
    final byId = <String, ChatMessage>{for (final m in list) m.messageId: m};
    return <ChatMessage>[
      for (var i = 0; i < list.length; i++) _decorate(list[i], rows[i], byId, peerName),
    ];
  }

  ChatMessage _decorate(
    ChatMessage m,
    StoredMessage row,
    Map<String, ChatMessage> byId,
    String peerName,
  ) {
    ReplyPreview? reply;
    final target = row.replyTo;
    if (target != null) {
      final quoted = byId[target];
      reply = quoted == null
          ? ReplyPreview(text: l10n.replyMissing, senderName: '', fromMe: false, missing: true)
          : ReplyPreview(
              text: quoted.isFile ? quoted.attachment!.fileName : quoted.text,
              senderName: quoted.fromMe ? l10n.you : peerName,
              fromMe: quoted.fromMe,
            );
    }
    var reactions = const <MessageReactions>[];
    final cipher = row.reactionsCipher;
    if (cipher != null) {
      try {
        final json = jsonDecode(_cipher.decryptText(cipher));
        if (json is Map) {
          final byReactor = <String, String>{
            for (final e in json.entries)
              if (e.key is String && e.value is String) e.key as String: e.value as String,
          };
          reactions = MessageReactions.summarize(byReactor, IsarMessageStore.reactionMine);
        }
      } catch (_) {}
    }
    if (reply == null && reactions.isEmpty) return m;
    return ChatMessage(
      messageId: m.messageId,
      peerPubkey: m.peerPubkey,
      fromMe: m.fromMe,
      text: m.text,
      createdAt: m.createdAt,
      status: m.status,
      attachment: m.attachment,
      fileState: m.fileState,
      notice: m.notice,
      replyTo: target,
      reply: reply,
      reactions: reactions,
    );
  }

  @override
  Stream<ContactDetails?> watchContact(String peerPubkey) {
    return _watch(() => _isar.contacts.watchLazy(fireImmediately: true), (_) async {
      // Block system: `Contact.isBlocked` follows the blocklist (setBlocked
      // writes both; a contact made for a blocked key starts blocked,
      // `newContactFor`), so one read is enough.
      final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
      return contact == null ? null : _toDetails(contact);
    });
  }

  /// Block system: everyone in the blocklist, newest block first, plus
  /// contacts blocked before the blocklist existed (`Contact.isBlocked`).
  /// The name is the contact's current one when the chat still exists,
  /// else the name saved when blocking, else the anonymous name. Emits
  /// again when the blocklist or a contact changes.
  @override
  Stream<List<BlockedPerson>> watchBlockedUsers() {
    return _watch(
      () => _mergeChanges(<Stream<void> Function()>[
        () => _isar.blockedUsers.watchLazy(fireImmediately: true),
        () => _isar.contacts.watchLazy(),
      ]),
      (_) async {
        final rows = (await _isar.blockedUsers.where().findAll()).openedWith(_cipher);
        final legacy = (await _isar.contacts.filter().isBlockedEqualTo(true).findAll()).openedWith(
          _cipher,
        );
        final people = <BlockedPerson>[];
        final seen = <String>{};
        for (final row in rows) {
          if (!seen.add(row.pubkey)) continue;
          final contact = await _isar.contacts.byPubkey(_cipher, row.pubkey);
          people.add(
            BlockedPerson(
              pubkey: row.pubkey,
              npub: _npubOf(row.pubkey),
              displayName: contact != null
                  ? _displayName(contact)
                  : (_cleanName(row.name) ?? anonNameFor(row.pubkey)),
              blockedAt: row.blockedAt,
            ),
          );
        }
        for (final c in legacy) {
          if (!seen.add(c.pubkey)) continue;
          people.add(
            BlockedPerson(
              pubkey: c.pubkey,
              npub: _npubOf(c.pubkey),
              displayName: _displayName(c),
              blockedAt: c.createdAt,
            ),
          );
        }
        people.sort((a, b) => b.blockedAt.compareTo(a.blockedAt));
        return people;
      },
    );
  }

  /// One stream of the events of several Isar watchers, each registered
  /// only while someone listens (like a single watcher in [_watch]).
  static Stream<void> _mergeChanges(List<Stream<void> Function()> sources) {
    final subs = <StreamSubscription<void>>[];
    late final StreamController<void> controller;
    controller = StreamController<void>(
      onListen: () {
        for (final source in sources) {
          subs.add(source().listen(controller.add, onError: controller.addError));
        }
      },
      onPause: () {
        for (final sub in subs) {
          sub.pause();
        }
      },
      onResume: () {
        for (final sub in subs) {
          sub.resume();
        }
      },
      onCancel: () async {
        for (final sub in subs) {
          await sub.cancel();
        }
        subs.clear();
      },
    );
    return controller.stream;
  }

  /// Runs [load] at once and again after changes. Changes that arrive while
  /// a load runs are merged into one more load, so a burst of writes does
  /// not queue a full reload for each. The Isar watcher is only registered
  /// while someone listens and is stopped at once on cancel; [load] is told
  /// through its argument when the listener is gone.
  static Stream<T> _watch<T>(
    Stream<void> Function() changes,
    Future<T> Function(bool Function() cancelled) load,
  ) {
    StreamSubscription<void>? sub;
    var cancelled = false;
    var loading = false;
    var changedAgain = false;
    late final StreamController<T> controller;
    bool isCancelled() => cancelled;

    Future<void> run() async {
      loading = true;
      try {
        do {
          changedAgain = false;
          try {
            final value = await load(isCancelled);
            if (!cancelled && !controller.isClosed) controller.add(value);
          } catch (error, stack) {
            if (!cancelled && !controller.isClosed) controller.addError(error, stack);
          }
        } while (changedAgain && !cancelled);
      } finally {
        loading = false;
      }
    }

    controller = StreamController<T>(
      onListen: () {
        sub = changes().listen(
          (_) {
            if (loading) {
              changedAgain = true;
            } else {
              unawaited(run());
            }
          },
          onError: controller.addError,
          onDone: controller.close,
        );
      },
      onPause: () => sub?.pause(),
      onResume: () => sub?.resume(),
      onCancel: () {
        cancelled = true;
        return sub?.cancel();
      },
    );
    return controller.stream;
  }

  /// Throws [ArgumentError] when [peerPubkey] is not a valid lowercase hex
  /// public key. An existing contact only gets [localName] if it has none.
  @override
  Future<void> ensureContact(String peerPubkey, {String? localName}) async {
    if (!isValidPublicKeyHex(peerPubkey)) throw ArgumentError('Invalid public key');
    final name = _cleanName(localName);
    await _write(() async {
      final existing = await _isar.contacts.byPubkey(_cipher, peerPubkey);
      if (existing == null) {
        await _isar.contacts.putSealed(
          _cipher,
          (await newContactFor(_isar, _cipher, peerPubkey, _now()))..localName = name,
        );
      } else if (name != null && _cleanName(existing.localName) == null) {
        await _isar.contacts.putSealed(_cipher, existing..localName = name);
      }
    });
  }

  /// Trims [localName]; an empty name removes it.
  @override
  Future<void> renameContact(String peerPubkey, String? localName) {
    final name = _cleanName(localName);
    return _update(peerPubkey, (c) {
      if (c.localName == name) return false;
      c.localName = name;
      return true;
    });
  }

  @override
  Future<void> setFavorite(String peerPubkey, bool value) => _update(peerPubkey, (c) {
    if (c.isFavorite == value) return false;
    c.isFavorite = value;
    return true;
  });

  /// Block system: blocks or unblocks [peerPubkey], with or without a chat
  /// (a key pasted on "Người dùng đã chặn" has none). Writes the blocklist
  /// row ([BlockedUser], kept when the chat is deleted) and the contact's
  /// flag in one transaction. Nothing is sent to the person: like bitchat,
  /// a block is silent. Throws [ArgumentError] for an invalid key.
  @override
  Future<void> setBlocked(String peerPubkey, bool value) {
    final key = peerPubkey.trim().toLowerCase();
    if (!isValidPublicKeyHex(key)) throw ArgumentError(l10n.invalidPublicKey);
    return _write(() async {
      final contact = await _isar.contacts.byPubkey(_cipher, key);
      if (contact != null && contact.isBlocked != value) {
        await _isar.contacts.putSealed(_cipher, contact..isBlocked = value);
      }
      if (!value) {
        await _isar.blockedUsers.deleteByPubkeyOf(_cipher, key);
        return;
      }
      final existing = await _isar.blockedUsers.byPubkey(_cipher, key);
      await _isar.blockedUsers.putSealed(
        _cipher,
        (existing ?? (BlockedUser()..pubkey = key))
          ..name = contact == null ? existing?.name : _displayName(contact)
          ..blockedAt = existing?.blockedAt ?? _now(),
      );
    });
  }

  @override
  Future<void> setVerified(String peerPubkey, bool value) => _update(peerPubkey, (c) {
    if (c.isVerified == value) return false;
    c.isVerified = value;
    return true;
  });

  @override
  Future<void> markChatRead(String peerPubkey) => _update(peerPubkey, (c) {
    if (c.unreadCount == 0) return false;
    c.unreadCount = 0;
    return true;
  });

  /// Removes the contact and its messages. Processed gift-wrap ids are kept
  /// so the same events are not imported again from relays. Block system:
  /// the block stays (in [BlockedUser], with the name the chat had), so a
  /// blocked person cannot come back by writing again after the chat is
  /// deleted.
  @override
  Future<void> deleteChat(String peerPubkey) {
    return _write(() async {
      final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
      final existing = await _isar.blockedUsers.byPubkey(_cipher, peerPubkey);
      if (contact != null && (contact.isBlocked || existing != null)) {
        await _isar.blockedUsers.putSealed(
          _cipher,
          (existing ?? (BlockedUser()..pubkey = peerPubkey))
            ..name = _displayName(contact)
            ..blockedAt = existing?.blockedAt ?? _now(),
        );
      }
      await _isar.storedMessages
          .where()
          .peerIndexEqualToAnyCreatedAt(_cipher.pubkeyIndex(peerPubkey))
          .deleteAll();
      await _isar.contacts.deleteByPubkeyOf(_cipher, peerPubkey);
    });
  }

  /// Applies [change] to an existing contact; writes only when it returns
  /// true, so no-op calls do not wake the watchers.
  Future<void> _update(String peerPubkey, bool Function(Contact) change) {
    return _write(() async {
      final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
      if (contact == null || !change(contact)) return;
      await _isar.contacts.putSealed(_cipher, contact);
    });
  }

  /// A write asked for before a wipe that did not start yet is dropped.
  Future<void> _write(Future<void> Function() change) {
    return IsarDatabase.writeUnlessWiped<void>(_isar, change, skipped: null);
  }

  Future<List<ChatSummary>> _loadChats(_TextCache previews, bool Function() cancelled) async {
    final contacts = await openSliced(
      await _isar.contacts.where().findAll(),
      (c) => c.openWith(_cipher),
      cancelled,
    );
    // Block system: keys in the blocklist show as blocked even when the
    // contact row was created after the block (a new chat with them).
    final blocked = <String>{
      for (final row in (await _isar.blockedUsers.where().findAll()).openedWith(_cipher))
        row.pubkey,
    };
    contacts.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      final byTime = _activityAt(b).compareTo(_activityAt(a));
      if (byTime != 0) return byTime;
      return b.id.compareTo(a.id);
    });
    final texts = await previews.decryptAll(
      contacts,
      (c) => c.id,
      (c) => c.lastMessageAt == null ? null : c.lastPreviewCipher,
      cancelled,
    );
    return <ChatSummary>[
      for (var i = 0; i < contacts.length; i++)
        _toSummary(contacts[i], texts[i], blocked: blocked.contains(contacts[i].pubkey)),
    ];
  }

  /// Newest message time, or the creation time for an empty chat.
  static DateTime _activityAt(Contact c) => c.lastMessageAt ?? c.createdAt;

  /// [preview] is the decrypted preview (null when there is none).
  ChatSummary _toSummary(Contact c, String? preview, {bool blocked = false}) {
    final hasMessage = c.lastMessageAt != null;
    return ChatSummary(
      peerPubkey: c.pubkey,
      displayName: _displayName(c),
      lastMessageText: !hasMessage ? null : preview ?? undecryptableMessageText,
      lastMessageAt: c.lastMessageAt,
      lastMessageFromMe: hasMessage && c.lastFromMe,
      lastMessageStatus: hasMessage ? c.lastStatus : null,
      unreadCount: c.unreadCount,
      isFavorite: c.isFavorite,
      isBlocked: c.isBlocked || blocked,
      activityAt: _activityAt(c),
    );
  }

  /// [fileJson] is the decrypted file details, null for a text message.
  ChatMessage _toChatMessage(StoredMessage m, String text, String? fileJson) {
    FileAttachment? attachment;
    var fileState = FileState.none;
    if (fileJson != null) {
      try {
        attachment = FileAttachment.fromJsonString(fileJson);
        fileState = m.fileState;
      } catch (_) {
        // Unreadable details (placeholder text or broken JSON): shown as a
        // file Haha cannot handle, never as a crash.
        attachment = FileAttachment(
          fileName: undecryptableMessageText,
          size: 0,
          mimeType: 'application/octet-stream',
        );
        fileState = FileState.unsupported;
      }
    }
    return ChatMessage(
      messageId: m.messageId,
      peerPubkey: m.peerPubkey,
      fromMe: m.fromMe,
      text: text,
      createdAt: m.createdAt,
      status: m.status,
      attachment: attachment,
      fileState: fileState,
      notice: m.notice,
    );
  }

  ContactDetails _toDetails(Contact c, {bool blocked = false}) => ContactDetails(
    pubkey: c.pubkey,
    npub: _npubOf(c.pubkey),
    displayName: _displayName(c),
    localName: c.localName,
    peerNickname: c.peerNickname,
    isFavorite: c.isFavorite,
    isBlocked: c.isBlocked || blocked,
    isVerified: c.isVerified,
    friendState: c.friendState,
  );

  static String _displayName(Contact c) =>
      displayNameFor(publicKeyHex: c.pubkey, localName: c.localName, peerNickname: c.peerNickname);

  static String _npubOf(String pubkey) {
    try {
      return Nip19.encodeNpub(pubkey);
    } on ArgumentError {
      return pubkey;
    }
  }

  static String? _cleanName(String? name) {
    final trimmed = name?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// Texts one watch stream already decrypted, by row id. A row is decrypted
/// again only when its ciphertext or the at-rest key changed: pure-Dart
/// AES-GCM costs about 0.1 ms for a short text and much more for a long
/// one, so decrypting a whole long chat on every tick froze the screen.
class _TextCache {
  _TextCache(this._cipher);

  final AtRestCipher _cipher;
  Map<int, _CachedText> _texts = <int, _CachedText>{};

  /// Longest run of decryption before frames get a chance to be drawn.
  static const Duration _slice = Duration(milliseconds: 6);

  /// The text of each row, in order: null where [cipherOf] gives null, the
  /// placeholder where the ciphertext cannot be decrypted. Rows that are no
  /// longer listed are forgotten. Stops early (with a partial result) once
  /// [cancelled] returns true.
  Future<List<String?>> decryptAll<R>(
    List<R> rows,
    int Function(R row) idOf,
    List<int>? Function(R row) cipherOf,
    bool Function() cancelled,
  ) async {
    final keyVersion = _cipher.keyVersion;
    final next = <int, _CachedText>{};
    final texts = List<String?>.filled(rows.length, null);
    final slice = Stopwatch()..start();
    for (var i = 0; i < rows.length; i++) {
      final cipherText = cipherOf(rows[i]);
      if (cipherText == null) continue;
      final id = idOf(rows[i]);
      final cached = _texts[id];
      if (cached != null && cached.keyVersion == keyVersion && cached.sameCipher(cipherText)) {
        texts[i] = cached.text;
        next[id] = cached;
        continue;
      }
      final text = _decryptOrPlaceholder(cipherText);
      texts[i] = text;
      next[id] = _CachedText(cipherText, text, keyVersion);
      if (slice.elapsed > _slice) {
        await Future<void>.delayed(Duration.zero);
        if (cancelled()) return texts;
        slice.reset();
      }
    }
    _texts = next;
    return texts;
  }

  String _decryptOrPlaceholder(List<int> data) {
    try {
      return _cipher.decryptText(data);
    } on FormatException {
      return undecryptableMessageText;
    }
  }
}

class _CachedText {
  _CachedText(this.cipherText, this.text, this.keyVersion);

  final List<int> cipherText;
  final String text;
  final int keyVersion;

  bool sameCipher(List<int> other) {
    if (other.length != cipherText.length) return false;
    for (var i = 0; i < other.length; i++) {
      if (other[i] != cipherText[i]) return false;
    }
    return true;
  }
}
