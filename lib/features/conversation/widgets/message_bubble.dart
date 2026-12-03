import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/time_format.dart';
import '../../../domain/chat_models.dart';
import '../../../domain/file_models.dart';
import '../../../domain/message_status.dart';
import 'conversation_parts.dart';
import 'file_message_content.dart';
import 'message_actions.dart';
import '../../../l10n/l10n.dart';

/// One message (frame 15): white / light blue bubble with the text, the send
/// time and, for own messages, the delivery tick.
///
/// Module 2 + 7: a file message shows [FileMessageContent] instead of the
/// text and, while the file still waits to go directly to the other phone,
/// the 72-hour expiry line under the bubble; pictures are previewed inside
/// the bubble.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onTap,
    required this.onLongPress,
    this.fileProgress,
    this.fileIssues,
    this.onSaveFile,
    this.onRetryDownload,
    this.onCancelUpload,
    this.onApproveDirect,
    this.onLoadImagePreview,
    this.onPlay,
    this.onReact,
  });

  /// Widest bubbles in Figma, relative to the 392 px message column
  /// (incoming 278 px; outgoing a little over 356 px).
  static const double incomingWidthFactor = 278 / 392;
  static const double outgoingWidthFactor = 0.93;

  final ChatMessage message;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// Module 2: progress of every file transfer ([FileTransferService.progress]).
  final ValueListenable<Map<String, FileProgress>>? fileProgress;

  /// Module 7: why a direct transfer waits ([FileTransferService.issues]).
  final ValueListenable<Map<String, DirectTransferIssue>>? fileIssues;
  final VoidCallback? onSaveFile;
  final VoidCallback? onRetryDownload;
  final VoidCallback? onCancelUpload;

  /// Module 7: "Vẫn gửi thẳng" / "Vẫn nhận thẳng" while Tor is on.
  final VoidCallback? onApproveDirect;

  /// Module 2: decrypts a picture into memory for the preview in the bubble.
  final Future<Uint8List?> Function()? onLoadImagePreview;

  /// 26/11/2026: plays a video or audio file.
  final VoidCallback? onPlay;

  /// 26/11/2026: a reaction chip was tapped (toggles ours).
  final void Function(String emoji)? onReact;

  static const ValueListenable<Map<String, FileProgress>> _noProgress = _NoProgress();

  static const Set<FileState> _hideExpiry = <FileState>{
    FileState.unsupported,
    FileState.transferred,
    FileState.downloaded,
    FileState.corrupted,
  };

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final mine = message.fromMe;
    final failed = mine && message.status.canRetry;
    final timeColor = mine ? p.bubbleOutTime : p.textSecondary;
    // Module 7: end of the 72 hours the sender keeps the file waiting; not
    // shown once the file reached the receiver, nor for a file Haha cannot
    // handle.
    final expiresAt = _hideExpiry.contains(message.fileState)
        ? null
        : message.attachment?.expiresAt;

    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 7),
      decoration: BoxDecoration(
        color: mine ? p.bubbleOut : p.bubbleIn,
        gradient: mine ? p.bubbleOutGradient : null,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (message.reply != null) QuotedReply(preview: message.reply!),
            if (message.isFile)
              FileMessageContent(
                message: message,
                progress: fileProgress ?? _noProgress,
                issues: fileIssues,
                onSave: onSaveFile,
                onRetryDownload: onRetryDownload,
                onCancelUpload: onCancelUpload,
                onApproveDirect: onApproveDirect,
                loadPreview: onLoadImagePreview,
                onPlay: onPlay,
              )
            else
              Text(message.text, style: AppTextStyles.bubble.copyWith(color: p.textPrimary)),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    TimeFormat.clock(message.createdAt),
                    style: AppTextStyles.bubbleTime.copyWith(color: timeColor),
                  ),
                  if (mine) ...<Widget>[
                    const SizedBox(width: 3),
                    MessageTick(status: message.status, pendingColor: timeColor),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final factor = mine ? outgoingWidthFactor : incomingWidthFactor;
        return Column(
          crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: <Widget>[
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * factor),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                onLongPress: onLongPress,
                child: bubble,
              ),
            ),
            if (message.reactions.isNotEmpty)
              ReactionChips(reactions: message.reactions, onTap: onReact),
            if (expiresAt != null) FileExpiryLine(expiresAt: expiresAt),
            if (failed)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Text(
                    l10n.notSentTapToResend,
                    style: AppTextStyles.bubbleTime.copyWith(
                      color: AppColors.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// No transfer running (bubbles built without a file service, in tests).
class _NoProgress implements ValueListenable<Map<String, FileProgress>> {
  const _NoProgress();

  @override
  Map<String, FileProgress> get value => const <String, FileProgress>{};

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
