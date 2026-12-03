import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/chat_models.dart';
import '../../../l10n/l10n.dart';

/// 26/11/2026: message actions (reply/quote and emoji reactions) shared by
/// private chats and groups. No editing or deleting, by design.

/// The quoted message at the top of a reply bubble.
class QuotedReply extends StatelessWidget {
  const QuotedReply({super.key, required this.preview, this.onTap});

  final ReplyPreview preview;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        key: const Key('quoted-reply'),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        decoration: BoxDecoration(
          color: AppPalette.of(context).accent.withValues(alpha: 0.10),
          border: Border(left: BorderSide(color: AppPalette.of(context).accent, width: 3)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (preview.senderName.isNotEmpty)
              Text(
                preview.senderName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.rowSubtitle.copyWith(
                  color: AppPalette.of(context).accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              preview.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.rowSubtitle.copyWith(
                color: p.textSecondary,
                fontStyle: preview.missing ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The emoji under a bubble ("👍 2"); ours are highlighted. Tapping one
/// toggles our own reaction with that emoji.
class ReactionChips extends StatelessWidget {
  const ReactionChips({super.key, required this.reactions, this.onTap});

  final List<MessageReactions> reactions;
  final void Function(String emoji)? onTap;

  @override
  Widget build(BuildContext context) {
    if (reactions.isEmpty) return const SizedBox.shrink();
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: <Widget>[
          for (final r in reactions)
            Semantics(
              button: onTap != null,
              label: l10n.reactWith(r.emoji),
              child: InkWell(
                key: Key('reaction-${r.emoji}'),
                borderRadius: BorderRadius.circular(12),
                onTap: onTap == null ? null : () => onTap!(r.emoji),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: r.mine ? AppPalette.of(context).accent.withValues(alpha: 0.18) : p.card,
                    border: Border.all(
                      color: r.mine ? AppPalette.of(context).accent : p.textSecondary.withValues(alpha: 0.3),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    r.count > 1 ? l10n.reactionsLabel(r.emoji, r.count) : r.emoji,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Row of [quickReactions] at the top of the message menu. [current] is our
/// reaction now (tapping it again takes it back).
class ReactionPicker extends StatelessWidget {
  const ReactionPicker({super.key, required this.current, required this.onPick});

  final String? current;
  final void Function(String emoji) onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          for (final e in quickReactions)
            Semantics(
              button: true,
              label: l10n.reactWith(e),
              child: InkWell(
                key: Key('pick-reaction-$e'),
                customBorder: const CircleBorder(),
                onTap: () => onPick(e),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: current == e ? AppPalette.of(context).accent.withValues(alpha: 0.18) : null,
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 24)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Above the composer while answering a message: "Đang trả lời X", its
/// text, and a button to cancel.
class ReplyBar extends StatelessWidget {
  const ReplyBar({super.key, required this.name, required this.text, required this.onCancel});

  final String name;
  final String text;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      key: const Key('reply-bar'),
      color: p.background,
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
      child: Row(
        children: <Widget>[
          Icon(LucideIcons.reply, size: 20, color: AppPalette.of(context).accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.replyingTo(name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(
                    color: AppPalette.of(context).accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('reply-cancel'),
            tooltip: l10n.cancelReply,
            icon: Icon(LucideIcons.x, size: 20, color: p.textSecondary),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

/// Our current emoji in [reactions], if any.
String? myReaction(List<MessageReactions> reactions) {
  for (final r in reactions) {
    if (r.mine) return r.emoji;
  }
  return null;
}
