import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/contact_avatar.dart';
import '../../../core/widgets/room_avatar.dart';
import '../../../domain/chat_models.dart';
import '../../../domain/message_status.dart';
import 'status_tick.dart';
import '../../../l10n/l10n.dart';

/// One row of the chat list (frame 08): avatar, name, time, preview, badge.
/// Module 4: a group or channel shows its round icon instead of a letter.
class ChatRow extends StatelessWidget {
  const ChatRow({
    super.key,
    required this.chat,
    required this.now,
    required this.onTap,
    required this.onLongPress,
  });

  static const double height = 70;

  final ChatSummary chat;

  /// Reference time for the time label ("09:46", "Hôm qua").
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final unread = chat.unreadCount > 0;
    final at = chat.lastMessageAt;
    final status = chat.lastMessageFromMe ? chat.lastMessageStatus : null;
    final preview = chat.lastMessageText;

    final nameRow = Row(
      children: <Widget>[
        Expanded(
          child: Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  chat.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.chatName.copyWith(color: p.textPrimary),
                ),
              ),
              if (chat.isFavorite) ...<Widget>[
                const SizedBox(width: 5),
                const FilledStar(size: 14),
              ],
              if (chat.isBlocked) ...<Widget>[
                const SizedBox(width: 5),
                Icon(
                  LucideIcons.ban,
                  size: 14,
                  color: p.textSecondary,
                  semanticLabel: l10n.blocked,
                ),
              ],
            ],
          ),
        ),
        if (status != null && status != MessageStatus.received) ...<Widget>[
          const SizedBox(width: 8),
          StatusTick(status: status),
        ],
        if (at != null) ...<Widget>[
          const SizedBox(width: 8),
          Text(
            TimeFormat.listLabel(at, now: now),
            style: AppTextStyles.listTime.copyWith(
              color: unread ? AppPalette.of(context).accent : p.textSecondary,
            ),
          ),
        ],
      ],
    );

    final previewRow = Row(
      children: <Widget>[
        Expanded(
          child: Text(
            preview ?? l10n.noMessagesYet,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.chatPreview.copyWith(
              color: p.textSecondary,
              fontStyle: preview == null ? FontStyle.italic : null,
            ),
          ),
        ),
        if (unread) ...<Widget>[const SizedBox(width: 8), _UnreadBadge(count: chat.unreadCount)],
      ],
    );

    // Minimum sizes rather than fixed ones: with a large system font size the
    // row grows instead of cutting the text.
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: height),
        child: Row(
          children: <Widget>[
            const SizedBox(width: 14),
            if (chat.isRoom)
              RoomAvatar(isChannel: chat.kind == ChatKind.channel, size: AppDimens.chatListAvatar)
            else
              ContactAvatar(
                publicKeyHex: chat.peerPubkey,
                name: chat.displayName,
                size: AppDimens.chatListAvatar,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                // Glyph tops 16 and 38 px below the row top, as in Figma.
                children: <Widget>[
                  ConstrainedBox(constraints: const BoxConstraints(minHeight: 19), child: nameRow),
                  const SizedBox(height: 2),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 20),
                    child: previewRow,
                  ),
                  const SizedBox(height: 3),
                ],
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: l10n.unreadMessages(count),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 22, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppPalette.of(context).accent,
          borderRadius: BorderRadius.circular(AppDimens.radius),
        ),
        child: Text(count > 999 ? '999+' : '$count', style: AppTextStyles.badge),
      ),
    );
  }
}
