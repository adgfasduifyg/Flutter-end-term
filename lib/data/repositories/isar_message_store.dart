import 'dart:convert';

import 'package:isar_community/isar.dart';

import '../../domain/chat_notice.dart';
import '../../domain/friend_models.dart';
import '../../domain/file_models.dart';
import '../../domain/message_status.dart';
import '../../files/file_message_store.dart';
import '../../messaging/file_message_codec.dart';
import '../../messaging/message_store.dart';
import '../local/at_rest_cipher.dart';
import '../local/isar_database.dart';
import '../local/sealed_rows.dart';
import '../models/blocked_user.dart';
import '../models/contact.dart';
import '../models/crypto_state.dart';
import '../models/processed_event.dart';
import '../models/stored_message.dart';

/// Chat-list previews keep at most this many characters of the message.
const int chatPreviewMaxRunes = 200;

/// New contact row for [pubkey] (no message yet).
Contact newContact(String pubkey, DateTime now) => Contact()
  ..pubkey = pubkey
  ..createdAt = now;

/// Block system: [newContact] that starts blocked when [pubkey] is in the
/// blocklist (`BlockedUser`), e.g. a new chat with a key blocked earlier or
/// whose chat was deleted, so `Contact.isBlocked` is always up to date for
/// the screens.
Future<Contact> newContactFor(Isar isar, AtRestCipher cipher, String pubkey, DateTime now) async =>
    newContact(pubkey, now)..isBlocked = await isar.blockedUsers.hasPubkey(cipher, pubkey);

/// Beginning of [text] for the chat-list preview.
String chatPreviewOf(String text) {
  final runes = text.runes;
  if (runes.length <= chatPreviewMaxRunes) return text;
  return String.fromCharCodes(runes.take(chatPreviewMaxRunes));
}

/// [MessageStore] backed by Isar. Text and rumor JSON are encrypted with
/// [AtRestCipher] before they are written; every multi-step change runs in
/// one write transaction.
///
/// Also the [FileMessageStore] of module 2: file details (name, size, link,
/// expiry) are encrypted the same way, in [StoredMessage.fileCipher].
class IsarMessageStore implements MessageStore, FileMessageStore {
  IsarMessageStore(this._isar, this._cipher, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final Isar _isar;
  final AtRestCipher _cipher;
  final DateTime Function() _now;

  @override
  Future<bool> isEventProcessed(String eventId) async {
    return _isar.processedEvents.hasEvent(_cipher, eventId);
  }

  @override
  Future<void> markEventProcessed(String eventId) {
    return _write(() => _isar.processedEvents.addEvent(_cipher, eventId, _now()));
  }

  /// Deletes processed gift-wrap ids older than [maxAge] before the last
  /// inbox sync. Relays are asked for at most 24 hours before the last sync
  /// (and never more than 72 hours before now), so older ids are not
  /// needed. Counted from the last sync and not from
  /// now: after weeks without a sync the relays return those wraps again,
  /// and without their ids a deleted chat would come back.
  Future<void> pruneProcessedEvents({Duration maxAge = const Duration(days: 14)}) async {
    var reference = _now();
    final lastSync = await lastInboxSync();
    if (lastSync > 0) {
      final synced = DateTime.fromMillisecondsSinceEpoch(lastSync * 1000, isUtc: true);
      if (synced.isBefore(reference)) reference = synced;
    }
    final cutoff = reference.subtract(maxAge);
    await _isar.writeTxn(() async {
      await _isar.processedEvents.where().processedAtLessThan(cutoff).deleteAll();
    });
  }

  @override
  Future<bool> saveIncoming(IncomingRecord record, {required bool countAsUnread}) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      if (await _isar.storedMessages.hasMessageId(_cipher, record.messageId)) return false;
      final now = _now();
      final contact =
          await _isar.contacts.byPubkey(_cipher, record.peerPubkey) ??
          await newContactFor(_isar, _cipher, record.peerPubkey, now);
      final attachment = record.attachment;
      await _isar.storedMessages.putSealed(
        _cipher,
        StoredMessage()
          ..messageId = record.messageId
          ..peerPubkey = record.peerPubkey
          ..fromMe = false
          ..contentCipher = _cipher.encryptText(record.text)
          ..createdAt = record.createdAt
          ..storedAt = now
          ..status = MessageStatus.received
          ..fileState = attachment == null ? FileState.none : record.fileState
          ..fileCipher = attachment == null ? null : _cipher.encryptText(attachment.toJsonString())
          ..notice = record.notice
          ..replyTo = record.replyTo,
      );

      final isNewest = _isNotOlder(record.createdAt, contact.lastMessageAt);
      final nickname = record.peerNickname?.trim();
      if (nickname != null && nickname.isNotEmpty && (isNewest || contact.peerNickname == null)) {
        contact.peerNickname = nickname;
      }
      if (isNewest) {
        _setSummary(
          contact,
          record.messageId,
          record.notice != ChatNotice.none
              ? chatNoticePreview(record.notice, fromMe: false)
              : attachment == null
              ? record.text
              : FileMessageCodec.previewOf(attachment),
          record.createdAt,
          fromMe: false,
          status: MessageStatus.received,
        );
      }
      if (countAsUnread) contact.unreadCount++;
      await _isar.contacts.putSealed(_cipher, contact);
      return true;
    });
  }

  @override
  Future<void> saveOutgoing(OutgoingRecord record) {
    return _write(() async {
      // Same id means the same rumor: keep the stored copy and its status.
      if (await _isar.storedMessages.hasMessageId(_cipher, record.messageId)) return;
      final now = _now();
      final status = record.status == MessageStatus.received
          ? MessageStatus.pending
          : record.status;
      final contact =
          await _isar.contacts.byPubkey(_cipher, record.peerPubkey) ??
          await newContactFor(_isar, _cipher, record.peerPubkey, now);
      await _isar.storedMessages.putSealed(
        _cipher,
        StoredMessage()
          ..messageId = record.messageId
          ..peerPubkey = record.peerPubkey
          ..fromMe = true
          ..contentCipher = _cipher.encryptText(record.text)
          ..rumorCipher = _cipher.encryptText(record.rumorJson)
          ..createdAt = record.createdAt
          ..storedAt = now
          ..status = status
          ..sentAt = status == MessageStatus.sent ? now : null
          ..notice = record.notice
          ..replyTo = record.replyTo,
      );
      if (_isNotOlder(record.createdAt, contact.lastMessageAt)) {
        _setSummary(
          contact,
          record.messageId,
          record.notice == ChatNotice.none
              ? record.text
              : chatNoticePreview(record.notice, fromMe: true),
          record.createdAt,
          fromMe: true,
          status: status,
        );
      }
      await _isar.contacts.putSealed(_cipher, contact);
    });
  }

  @override
  Future<OutgoingRecord?> getOutgoing(String messageId) async {
    final message = await _isar.storedMessages.byMessageId(_cipher, messageId);
    if (message == null || !message.fromMe) return null;
    return _toOutgoing(message);
  }

  @override
  Future<List<OutgoingRecord>> pendingOutgoing() async {
    final messages = await _isar.storedMessages
        .filter()
        .fromMeEqualTo(true)
        .statusEqualTo(MessageStatus.pending)
        .findAll()
        .then((rows) => rows.openedWith(_cipher));
    // Oldest first; equal times keep storage order.
    messages.sort((a, b) {
      final byTime = a.createdAt.compareTo(b.createdAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return <OutgoingRecord>[for (final message in messages) ?_toOutgoing(message)];
  }

  @override
  Future<void> updateOutgoingStatus(String messageId, MessageStatus status) {
    return _write(() async {
      final message = await _isar.storedMessages.byMessageId(_cipher, messageId);
      if (message == null || !message.fromMe) return;
      await _moveStatus(message, status);
    });
  }

  /// Keys of the reactions JSON of a private chat.
  static const String reactionMine = 'me';
  static const String reactionPeer = 'peer';

  @override
  Future<bool> setReaction(
    String peerPubkey,
    String messageId,
    String emoji, {
    required bool mine,
  }) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      final message = await _isar.storedMessages.byMessageId(_cipher, messageId);
      if (message == null || message.peerPubkey != peerPubkey) return false;
      final current = <String, String>{};
      final cipher = message.reactionsCipher;
      if (cipher != null) {
        try {
          final json = jsonDecode(_cipher.decryptText(cipher));
          if (json is Map) {
            json.forEach((k, v) {
              if (k is String && v is String) current[k] = v;
            });
          }
        } catch (_) {}
      }
      final key = mine ? reactionMine : reactionPeer;
      if (emoji.isEmpty) {
        current.remove(key);
      } else {
        current[key] = emoji;
      }
      message.reactionsCipher = current.isEmpty ? null : _cipher.encryptText(jsonEncode(current));
      await _isar.storedMessages.putSealed(_cipher, message);
      return true;
    });
  }

  @override
  Future<bool> isBlocked(String peerPubkey) => IsarDatabase.isBlocked(_isar, _cipher, peerPubkey);

  @override
  Future<(List<String>, DateTime?)> inboxRelays(String peerPubkey) async {
    final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
    if (contact == null) return (<String>[], null);
    return (List<String>.of(contact.inboxRelays), contact.inboxRelaysFetchedAt);
  }

  /// Kept on the contact row only: a lookup alone does not create a chat.
  @override
  Future<void> setInboxRelays(String peerPubkey, List<String> relays) {
    return _write(() async {
      final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
      if (contact == null) return;
      contact
        ..inboxRelays = List<String>.of(relays)
        ..inboxRelaysFetchedAt = _now();
      await _isar.contacts.putSealed(_cipher, contact);
    });
  }

  @override
  Future<int> lastInboxSync() async => (await IsarDatabase.readSettings(_isar)).lastInboxSyncAt;

  @override
  Future<String?> readState(String key) async {
    final row = await _isar.cryptoStates.getByHandle(_cipher.blindIndex('state', key));
    if (row == null) return null;
    return (_openState(row))?.$2;
  }

  @override
  Future<void> writeState(String key, String? value) {
    final handle = _cipher.blindIndex('state', key);
    return _write(() async {
      if (value == null) {
        await _isar.cryptoStates.deleteByHandle(handle);
        return;
      }
      await _isar.cryptoStates.putByHandle(
        CryptoState()
          ..handle = handle
          ..group = key.split(':').first
          ..data = _cipher.encryptText(jsonEncode(<String, String>{'k': key, 'v': value})),
      );
    });
  }

  @override
  Future<List<String>> readStateGroup(String group) async {
    final rows = await _isar.cryptoStates.where().groupEqualTo(group).findAll();
    return <String>[
      for (final r in rows)
        if (_openState(r) case (_, final String v)) v,
    ];
  }

  (String, String)? _openState(CryptoState row) {
    try {
      final j = jsonDecode(_cipher.decryptText(row.data)) as Map<String, dynamic>;
      return (j['k'] as String, j['v'] as String);
    } catch (_) {
      return null; // written under an older at-rest key
    }
  }

  @override
  Future<void> setLastInboxSync(int unixSeconds) {
    return IsarDatabase.updateSettings(_isar, (s) => s.lastInboxSyncAt = unixSeconds);
  }

  @override
  Future<bool> inboxRelayListPublished() async {
    return (await IsarDatabase.readSettings(_isar)).inboxRelayListPublished;
  }

  @override
  Future<void> setInboxRelayListPublished(bool value) {
    return IsarDatabase.updateSettings(_isar, (s) => s.inboxRelayListPublished = value);
  }

  // --- Module 6: bạn bè ---

  @override
  Future<FriendRecord> friendOf(String peerPubkey) async {
    final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
    if (contact == null) return FriendRecord.none;
    return FriendRecord(contact.friendState, peerSignalAt: contact.friendSignalAt);
  }

  @override
  Future<void> setFriendState(String peerPubkey, FriendState state, {int? peerSignalAt}) {
    return _write(() async {
      final contact =
          await _isar.contacts.byPubkey(_cipher, peerPubkey) ??
          await newContactFor(_isar, _cipher, peerPubkey, _now());
      contact.friendState = state;
      if (peerSignalAt != null && peerSignalAt > contact.friendSignalAt) {
        contact.friendSignalAt = peerSignalAt;
      }
      await _isar.contacts.putSealed(_cipher, contact);
    });
  }

  @override
  Future<bool> isFriend(String peerPubkey) async {
    final contact = await _isar.contacts.byPubkey(_cipher, peerPubkey);
    if (contact?.friendState != FriendState.friends) return false;
    // Blocked friends get no files (the friendship itself is kept, so
    // unblocking restores it without a new request).
    return !await IsarDatabase.isBlocked(_isar, _cipher, peerPubkey);
  }

  // --- Module 2: tin nhắn file ---

  @override
  Future<void> saveOutgoingFileDraft({
    required String draftId,
    required String peerPubkey,
    required FileAttachment attachment,
    required DateTime createdAt,
  }) {
    return _write(() async {
      if (await _isar.storedMessages.hasMessageId(_cipher, draftId)) return;
      final now = _now();
      final contact =
          await _isar.contacts.byPubkey(_cipher, peerPubkey) ??
          await newContactFor(_isar, _cipher, peerPubkey, now);
      await _isar.storedMessages.putSealed(
        _cipher,
        StoredMessage()
          ..messageId = draftId
          ..peerPubkey = peerPubkey
          ..fromMe = true
          // Chưa có link: nội dung rỗng cho tới khi tải lên xong.
          ..contentCipher = _cipher.encryptText('')
          ..createdAt = createdAt
          ..storedAt = now
          ..status = MessageStatus.pending
          ..fileState = FileState.preparing
          ..fileCipher = _cipher.encryptText(attachment.toJsonString()),
      );
      if (_isNotOlder(createdAt, contact.lastMessageAt)) {
        _setSummary(
          contact,
          draftId,
          FileMessageCodec.previewOf(attachment),
          createdAt,
          fromMe: true,
          status: MessageStatus.pending,
        );
      }
      await _isar.contacts.putSealed(_cipher, contact);
    });
  }

  @override
  Future<bool> completeOutgoingFile(
    String draftId,
    OutgoingRecord record,
    FileAttachment attachment,
  ) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      final draft = await _isar.storedMessages.byMessageId(_cipher, draftId);
      if (draft == null || !draft.fromMe || draft.fileState != FileState.preparing) return false;
      // Id mới đã có (gần như không thể): giữ nguyên, không ghi đè.
      if (await _isar.storedMessages.hasMessageId(_cipher, record.messageId)) return false;
      draft
        ..messageId = record.messageId
        ..contentCipher = _cipher.encryptText(record.text)
        ..rumorCipher = _cipher.encryptText(record.rumorJson)
        ..fileCipher = _cipher.encryptText(attachment.toJsonString())
        ..fileState = FileState.uploaded
        ..createdAt = record.createdAt
        ..status = MessageStatus.pending;
      await _isar.storedMessages.putSealed(_cipher, draft);
      final contact = await _isar.contacts.byPubkey(_cipher, draft.peerPubkey);
      if (contact != null && contact.lastMessageId == draftId) {
        contact
          ..lastMessageId = record.messageId
          ..lastStatus = MessageStatus.pending;
        await _isar.contacts.putSealed(_cipher, contact);
      }
      return true;
    });
  }

  @override
  Future<FileMessageRecord?> getFileMessage(String messageId) async {
    final message = await _isar.storedMessages.byMessageId(_cipher, messageId);
    return message == null ? null : _toFileRecord(message);
  }

  @override
  Future<bool> updateFileState(String messageId, FileState state, {FileAttachment? attachment}) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      final message = await _isar.storedMessages.byMessageId(_cipher, messageId);
      if (message == null || message.fileCipher == null) return false;
      message.fileState = state;
      if (attachment != null) message.fileCipher = _cipher.encryptText(attachment.toJsonString());
      await _isar.storedMessages.putSealed(_cipher, message);
      // Bản nháp gửi đi: trạng thái file quyết định dấu trên tin nhắn.
      if (message.fromMe && state == FileState.uploadFailed) {
        await _moveStatus(message, MessageStatus.failed);
      } else if (message.fromMe && state == FileState.preparing) {
        await _moveStatus(message, MessageStatus.pending);
      }
      return true;
    });
  }

  @override
  Future<List<FileMessageRecord>> fileMessagesIn(Set<FileState> states, {bool? fromMe}) async {
    if (states.isEmpty) return const <FileMessageRecord>[];
    final messages = await _isar.storedMessages
        .filter()
        .anyOf(states, (q, FileState state) => q.fileStateEqualTo(state))
        .optional(fromMe != null, (q) => q.fromMeEqualTo(fromMe!))
        .findAll()
        .then((rows) => rows.openedWith(_cipher));
    messages.sort((a, b) {
      final byTime = a.createdAt.compareTo(b.createdAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return <FileMessageRecord>[for (final message in messages) ?_toFileRecord(message)];
  }

  @override
  Future<bool> deleteFileDraft(String draftId) {
    return IsarDatabase.writeUnlessWiped(_isar, skipped: false, () async {
      final draft = await _isar.storedMessages.byMessageId(_cipher, draftId);
      if (draft == null ||
          !draft.fromMe ||
          (draft.fileState != FileState.preparing && draft.fileState != FileState.uploadFailed)) {
        return false;
      }
      await _isar.storedMessages.delete(draft.id);
      final contact = await _isar.contacts.byPubkey(_cipher, draft.peerPubkey);
      if (contact != null && contact.lastMessageId == draftId) {
        // Dòng xem trước quay về tin nhắn mới nhất còn lại.
        final newest = await _isar.storedMessages
            .where(sort: Sort.desc)
            .peerIndexEqualToAnyCreatedAt(_cipher.pubkeyIndex(draft.peerPubkey))
            .findFirst();
        newest?.openWith(_cipher, knownPeer: draft.peerPubkey);
        if (newest == null) {
          contact
            ..lastMessageAt = null
            ..lastMessageId = null
            ..lastPreviewCipher = null
            ..lastFromMe = false
            ..lastStatus = MessageStatus.received;
        } else {
          final preview = _previewOf(newest);
          contact
            ..lastMessageAt = newest.createdAt
            ..lastMessageId = newest.messageId
            ..lastPreviewCipher = preview == null
                ? null
                : _cipher.encryptText(chatPreviewOf(preview))
            ..lastFromMe = newest.fromMe
            ..lastStatus = newest.status;
        }
        await _isar.contacts.putSealed(_cipher, contact);
      }
      return true;
    });
  }

  @override
  Future<Set<String>> referencedBlobHashes() async {
    final messages = await _isar.storedMessages
        .filter()
        .not()
        .fileStateEqualTo(FileState.none)
        .findAll()
        .then((rows) => rows.openedWith(_cipher));
    return <String>{for (final message in messages) ?_toFileRecord(message)?.attachment.blobSha256};
  }

  /// Văn bản xem trước của [message], null khi không giải mã được.
  String? _previewOf(StoredMessage message) {
    if (message.notice != ChatNotice.none) {
      return chatNoticePreview(message.notice, fromMe: message.fromMe);
    }
    try {
      final file = message.fileCipher;
      if (file != null) {
        return FileMessageCodec.previewOf(FileAttachment.fromJsonString(_cipher.decryptText(file)));
      }
      return _cipher.decryptText(message.contentCipher);
    } on FormatException {
      return null;
    }
  }

  /// Null khi không phải tin nhắn file hoặc không giải mã được.
  FileMessageRecord? _toFileRecord(StoredMessage message) {
    final file = message.fileCipher;
    if (file == null) return null;
    try {
      return FileMessageRecord(
        messageId: message.messageId,
        peerPubkey: message.peerPubkey,
        fromMe: message.fromMe,
        createdAt: message.createdAt,
        status: message.status,
        fileState: message.fileState,
        attachment: FileAttachment.fromJsonString(_cipher.decryptText(file)),
      );
    } on FormatException {
      return null;
    }
  }

  /// Every write goes through here: a write asked for before a wipe that
  /// did not start yet is dropped instead of bringing data back.
  Future<void> _write(Future<void> Function() change) {
    return IsarDatabase.writeUnlessWiped<void>(_isar, change, skipped: null);
  }

  /// Applies an allowed forward move and refreshes the chat-list tick when
  /// [message] is the newest of its chat. Must run inside a write transaction.
  Future<void> _moveStatus(StoredMessage message, MessageStatus target) async {
    if (!canMoveStatus(message.status, target)) return;
    final now = _now();
    message.status = target;
    if (target == MessageStatus.sent) message.sentAt ??= now;
    await _isar.storedMessages.putSealed(_cipher, message);

    final contact = await _isar.contacts.byPubkey(_cipher, message.peerPubkey);
    if (contact != null && contact.lastMessageId == message.messageId) {
      contact.lastStatus = target;
      await _isar.contacts.putSealed(_cipher, contact);
    }
  }

  /// Outgoing status rules (28/11/2026, no receipts any more): pending ->
  /// sent/failed, failed -> pending/sent. Sent is final, and so are the
  /// legacy values of old rows.
  static bool canMoveStatus(MessageStatus from, MessageStatus to) {
    switch (from) {
      case MessageStatus.pending:
        return to == MessageStatus.sent || to == MessageStatus.failed;
      case MessageStatus.failed:
        return to == MessageStatus.pending || to == MessageStatus.sent;
      case MessageStatus.sent:
      case MessageStatus.legacyDelivered:
      case MessageStatus.legacyExpired:
      case MessageStatus.received:
        return false;
    }
  }

  void _setSummary(
    Contact contact,
    String messageId,
    String text,
    DateTime createdAt, {
    required bool fromMe,
    required MessageStatus status,
  }) {
    contact
      ..lastMessageAt = createdAt
      ..lastMessageId = messageId
      ..lastPreviewCipher = _cipher.encryptText(chatPreviewOf(text))
      ..lastFromMe = fromMe
      ..lastStatus = status;
  }

  /// A message replaces the chat summary unless it is older than the
  /// current newest one (late arrivals keep the list order stable).
  static bool _isNotOlder(DateTime createdAt, DateTime? lastMessageAt) {
    return lastMessageAt == null || !createdAt.isBefore(lastMessageAt);
  }

  /// Null when the stored text cannot be decrypted (for example after the
  /// at-rest key was replaced): such a message cannot be sent again.
  OutgoingRecord? _toOutgoing(StoredMessage message) {
    final rumor = message.rumorCipher;
    if (rumor == null) return null;
    try {
      return OutgoingRecord(
        messageId: message.messageId,
        peerPubkey: message.peerPubkey,
        text: _cipher.decryptText(message.contentCipher),
        createdAt: message.createdAt,
        rumorJson: _cipher.decryptText(rumor),
        status: message.status,
        notice: message.notice,
      );
    } on FormatException {
      return null;
    }
  }
}
