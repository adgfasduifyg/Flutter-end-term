import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repositories/isar_room_repository.dart';
import '../domain/chat_models.dart';
import '../domain/room_models.dart';
import '../domain/room_service.dart';
import '../domain/services.dart';
import '../messaging/messaging_engine.dart';
import '../nostr/keys.dart';
import '../rooms/room_engine.dart';
import '../rooms/room_protocol.dart';
import '../rooms/room_texts.dart';
import 'messaging_service_impl.dart';
import '../l10n/l10n.dart';

/// [RoomService] on top of the pure-Dart [RoomEngine]. A room engine is
/// created with every messaging engine (same identity, same relay pool) and
/// disposed with it; it receives group invites through the messaging
/// engine. New messages of rooms that are not on screen are notified like
/// private messages (the room id takes the place of the peer key).
class RoomServiceImpl implements RoomService, MessagingEngineObserver {
  RoomServiceImpl({
    required this._repository,
    required this._messaging,
    required this._notifications,
    required this._hideNotificationContent,
    required this._nickname,
    this._sendTimeout = const Duration(seconds: 30),
  }) {
    _messaging.addEngineObserver(this);
  }

  final IsarRoomRepository _repository;
  final MessagingServiceImpl _messaging;
  final NotificationService _notifications;
  final ValueListenable<bool> _hideNotificationContent;
  final ValueListenable<String?> _nickname;
  final Duration _sendTimeout;

  RoomEngine? _engine;
  StreamSubscription<RoomIncoming>? _incomingSub;
  String? _openRoom;

  /// The running engine, if any (for tests).
  @visibleForTesting
  RoomEngine? get engine => _engine;

  // --- MessagingEngineObserver ---

  @override
  void engineCreated(MessagingEngine engine, NostrKeyPair keys) {
    final old = _engine;
    if (old != null) unawaited(_disposeEngine(old));
    final rooms = RoomEngine(
      store: _repository,
      keys: keys,
      sendDirect: engine.sendRumor,
      nickname: () => _nickname.value,
      sendTimeout: _sendTimeout,
    );
    rooms.openRoom = _openRoom;
    _engine = rooms;
    _incomingSub = rooms.incoming.listen(_onIncoming);
    engine.setRumorHandler(RoomKinds.groupInvite, rooms.handleInvite);
    engine.addPoolClient(rooms);
  }

  @override
  void engineDisposed(MessagingEngine engine) {
    final rooms = _engine;
    _engine = null;
    if (rooms != null) unawaited(_disposeEngine(rooms));
  }

  Future<void> _disposeEngine(RoomEngine rooms) async {
    final sub = _incomingSub;
    _incomingSub = null;
    await sub?.cancel();
    await rooms.dispose();
  }

  Future<RoomEngine> _requireEngine() async {
    if (_engine == null) await _messaging.start();
    final engine = _engine;
    if (engine == null) throw StateError(l10n.noIdentityToUseGroupsAnd);
    return engine;
  }

  // --- RoomService ---

  @override
  Stream<List<ChatSummary>> watchRooms() => _repository.watchSummaries();

  @override
  Stream<RoomDetails?> watchRoom(String roomId) => _repository.watchRoom(roomId);

  @override
  Stream<List<RoomMessage>> watchMessages(String roomId) => _repository.watchMessages(roomId);

  @override
  bool isRoom(String id) => _repository.isRoom(id);

  @override
  Future<String> createGroup({
    required String name,
    List<String> members = const <String>[],
  }) async => (await _requireEngine()).createGroup(name: name, members: members);

  @override
  Future<int> addMembers(String roomId, List<String> members) async =>
      (await _requireEngine()).addMembers(roomId, members);

  @override
  String? parseGroupKey(String input) => GroupKeyCode.decode(input);

  @override
  Future<RoomPreview> previewGroup(String secretHex) async =>
      (await _requireEngine()).previewGroup(secretHex);

  @override
  Future<String> joinGroup(String secretHex, RoomPreview preview) async =>
      (await _requireEngine()).joinGroup(secretHex, preview);

  @override
  Future<void> leaveGroup(String roomId) async => (await _requireEngine()).leaveGroup(roomId);

  @override
  Future<void> approveJoin(String roomId, String pubkey) async =>
      (await _requireEngine()).approveJoin(roomId, pubkey);

  @override
  Future<void> declineJoin(String roomId, String pubkey) async =>
      (await _requireEngine()).declineJoin(roomId, pubkey);

  @override
  Future<void> removeMember(String roomId, String pubkey) async =>
      (await _requireEngine()).removeMember(roomId, pubkey);

  @override
  Future<void> rotateGroupKey(String roomId) async =>
      (await _requireEngine()).rotateGroupKey(roomId);

  @override
  Future<void> dissolveGroup(String roomId) async => (await _requireEngine()).dissolveGroup(roomId);

  @override
  Future<String> createChannel({required String name, String? about}) async =>
      (await _requireEngine()).createChannel(name: name, about: about);

  @override
  String? parseChannelCode(String input) => ChannelCode.parse(input);

  @override
  Future<RoomPreview> previewChannel(String channelPubkey) async =>
      (await _requireEngine()).previewChannel(channelPubkey);

  @override
  Future<String> followChannel(RoomPreview preview) async =>
      (await _requireEngine()).followChannel(preview);

  @override
  Future<void> removeChannel(String roomId) async => (await _requireEngine()).removeChannel(roomId);

  @override
  Future<String> sendText(String roomId, String text, {String? replyTo}) async =>
      (await _requireEngine()).sendText(roomId, text, replyTo: replyTo);

  @override
  Future<void> sendReaction(String roomId, String messageId, String emoji) async =>
      (await _requireEngine()).sendReaction(roomId, messageId, emoji);

  @override
  Future<void> retry(String messageId) async => (await _requireEngine()).retry(messageId);

  @override
  Future<void> markRead(String roomId) => _repository.markRead(roomId);

  @override
  Future<void> setFavorite(String roomId, bool value) => _repository.setFavorite(roomId, value);

  @override
  String shareLink(RoomDetails room) =>
      room.isGroup ? RoomLinks.group(room.shareCode) : RoomLinks.channel(room.shareCode);

  @override
  set openRoom(String? roomId) {
    _openRoom = roomId;
    _engine?.openRoom = roomId;
    if (roomId != null) unawaited(_quietly(() => _notifications.cancelForChat(roomId)));
  }

  // --- notifications ---

  Future<void> _onIncoming(RoomIncoming message) async {
    if (!message.countedAsUnread || _openRoom == message.roomId) return;
    final engine = _engine;
    try {
      final details = await _repository.watchRoom(message.roomId).first;
      if (details == null || !identical(engine, _engine) || _openRoom == message.roomId) return;
      String text;
      if (message.type == RoomMessageType.system) {
        final names = <String, String>{for (final m in details.members) m.pubkey: m.displayName};
        text = describeSystemLine(
          message.text,
          me: engine?.publicKeyHex ?? '',
          nameOf: (k) => names[k] ?? message.senderNickname ?? l10n.aMember,
        );
      } else if (details.isGroup) {
        final sender = details.members.where((m) => m.pubkey == message.senderPubkey).firstOrNull;
        text = '${sender?.displayName ?? message.senderNickname ?? l10n.aMember}: ${message.text}';
      } else {
        text = message.text;
      }
      await _notifications.showIncomingMessage(
        peerPubkey: message.roomId,
        senderName: details.name,
        text: text,
        hideContent: _hideNotificationContent.value,
      );
    } catch (_) {
      // Notifications are best effort.
    }
  }

  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}
