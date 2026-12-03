import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/room_removal.dart';
import '../../../domain/chat_models.dart';
import '../../../domain/room_models.dart';
import 'sheet_parts.dart';
import '../../../l10n/l10n.dart';

/// Long press on a chat: favorite / unfavorite, block / unblock (block
/// system, with a confirm) and delete (with a confirm). Module 4: for a
/// group or channel, leave / unfollow / delete instead.
Future<void> showChatActionsSheet(BuildContext context, ChatSummary chat) async {
  if (chat.isRoom) return _showRoomActions(context, chat);
  final chats = AppScope.of(context).chats;
  final messenger = ScaffoldMessenger.of(context);
  final action = await showChatSheet<_ChatAction>(
    context,
    (sheetContext) => _ChatActionsSheet(chat: chat),
  );
  if (action == null || !context.mounted) return;
  try {
    switch (action) {
      case _ChatAction.favorite:
        await chats.setFavorite(chat.peerPubkey, !chat.isFavorite);
      case _ChatAction.block:
        // Block system: silent, kept even if the chat is deleted later.
        final block = !chat.isBlocked;
        final ok = await confirmChatAction(
          context,
          title: block ? l10n.block(chat.displayName) : l10n.unblock(chat.displayName),
          message: block ? l10n.hahaWillIgnoreEveryMessageFile : l10n.youWillGetMessagesFilesAnd,
          confirmLabel: block ? l10n.block2 : l10n.unblock2,
        );
        if (ok) await chats.setBlocked(chat.peerPubkey, block);
      case _ChatAction.delete:
        final ok = await confirmChatAction(
          context,
          title: l10n.deleteChat,
          message: l10n.allMessagesWithWillBeDeleted(chat.displayName),
          confirmLabel: l10n.delete,
        );
        if (ok) await chats.deleteChat(chat.peerPubkey);
    }
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.thatDidNotWorkPleaseTry)));
  }
}

Future<void> _showRoomActions(BuildContext context, ChatSummary chat) async {
  final rooms = AppScope.of(context).rooms;
  final messenger = ScaffoldMessenger.of(context);
  final isGroup = chat.kind == ChatKind.group;
  // An own channel is deleted, a followed one unfollowed: ask the service.
  RoomDetails? room;
  try {
    room = await rooms.watchRoom(chat.peerPubkey).first;
  } catch (_) {
    room = null;
  }
  if (room == null || !context.mounted) return;
  final isOwner = room.isOwner;
  final String removeLabel;
  if (isGroup) {
    removeLabel = l10n.leaveGroup2;
  } else {
    removeLabel = isOwner ? l10n.deleteChannelFromPhone : l10n.unfollowChannel2;
  }
  final action = await showChatSheet<_ChatAction>(
    context,
    (sheetContext) => _ChatActionsSheet(chat: chat, deleteLabel: removeLabel),
  );
  if (action == null || !context.mounted) return;
  try {
    switch (action) {
      case _ChatAction.favorite:
        await rooms.setFavorite(chat.peerPubkey, !chat.isFavorite);
      case _ChatAction.block:
        // Not offered for rooms (see _ChatActionsSheet).
        return;
      case _ChatAction.delete:
        final texts = roomRemovalTexts(isGroup: isGroup, isOwner: isOwner, name: chat.displayName);
        final ok = await confirmChatAction(
          context,
          title: texts.title,
          message: texts.message,
          confirmLabel: texts.confirmLabel,
        );
        if (!ok) return;
        if (isGroup) {
          await rooms.leaveGroup(chat.peerPubkey);
        } else {
          await rooms.removeChannel(chat.peerPubkey);
        }
    }
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.thatDidNotWorkPleaseTry)));
  }
}

enum _ChatAction { favorite, block, delete }

class _ChatActionsSheet extends StatelessWidget {
  const _ChatActionsSheet({required this.chat, this.deleteLabel});

  final ChatSummary chat;
  final String? deleteLabel;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SafeArea(
      top: false,
      // Scrolls when taller than the screen (landscape, large font size).
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Text(
                chat.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.largeTitle.copyWith(color: p.textPrimary),
              ),
            ),
            SheetActionRow(
              icon: chat.isFavorite ? LucideIcons.starOff : LucideIcons.star,
              label: chat.isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
              onTap: () => Navigator.of(context).pop(_ChatAction.favorite),
            ),
            // Block system: private chats only (a group has no single sender).
            if (!chat.isRoom) ...<Widget>[
              Divider(height: 1, indent: 58, color: p.divider),
              SheetActionRow(
                key: const Key('chat-action-block'),
                icon: chat.isBlocked ? LucideIcons.circleCheck : LucideIcons.ban,
                label: chat.isBlocked ? l10n.unblock2 : l10n.block2,
                destructive: !chat.isBlocked,
                onTap: () => Navigator.of(context).pop(_ChatAction.block),
              ),
            ],
            Divider(height: 1, indent: 58, color: p.divider),
            SheetActionRow(
              icon: chat.kind == ChatKind.group ? LucideIcons.logOut : LucideIcons.trash2,
              label: deleteLabel ?? l10n.deleteChat2,
              destructive: true,
              onTap: () => Navigator.of(context).pop(_ChatAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}
