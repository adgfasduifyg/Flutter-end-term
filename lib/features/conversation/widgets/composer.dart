import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import 'conversation_parts.dart';
import '../../../l10n/l10n.dart';

/// Message input bar of frame 15: rounded "Nhắn tin..." field (up to 5 lines,
/// 4000 characters) and the round send button, disabled while empty.
///
/// Module 2: with [onAttach], a paperclip button on the left opens the
/// Android file picker ("Gửi file").
class Composer extends StatelessWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.onSend,
    this.maxLines = defaultMaxLines,
    this.onAttach,
    this.hintText,
  });

  /// Same limit as the messaging engine (see ARCHITECTURE.md).
  static const int maxLength = 4000;

  static const int defaultMaxLines = 5;

  /// Height of the bar without the text lines: 10 px above and below, the
  /// 1 px under the field and its 12.5 px text padding.
  static const double chromeHeight = 10 + 10 + 1 + 25;

  final TextEditingController controller;
  final VoidCallback onSend;

  /// Lines shown before the field scrolls (fewer when the screen is short).
  final int maxLines;

  /// Module 2: opens the file picker. No paperclip button when null.
  final VoidCallback? onAttach;

  /// Module 4: "Đăng bài lên kênh..." in an own channel.
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      color: p.background,
      child: SafeArea(
        top: false,
        child: Padding(
          // The paperclip button has its own 44 px tap area: less margin.
          padding: EdgeInsets.fromLTRB(onAttach == null ? 12 : 4, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              if (onAttach != null)
                Padding(
                  // Centered on the 44 px field, like the send button.
                  padding: const EdgeInsets.only(bottom: 1),
                  child: IconButton(
                    key: const Key('composer-attach'),
                    tooltip: l10n.sendFile,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    onPressed: onAttach,
                    icon: Icon(LucideIcons.paperclip, size: 24, color: p.textSecondary),
                  ),
                ),
              Expanded(
                child: Padding(
                  // 44 px field (43 in Figma, 44 for the tap target) centered on the
                  // 46 px button.
                  padding: const EdgeInsets.only(bottom: 1),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: p.field,
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                    ),
                    child: TextField(
                      key: const Key('composer-field'),
                      controller: controller,
                      minLines: 1,
                      maxLines: maxLines,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(maxLength),
                      ],
                      style: inputTextStyle.copyWith(color: p.textPrimary),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        filled: false,
                        contentPadding: const EdgeInsets.fromLTRB(18, 12.5, 16, 12.5),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: hintText ?? l10n.message,
                        hintStyle: inputTextStyle.copyWith(color: p.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) =>
                    _SendButton(onPressed: value.text.trim().isEmpty ? null : onSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: l10n.send,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: l10n.send,
        excludeSemantics: true,
        child: Opacity(
          // A gradient fades as a whole; a solid colour as before.
          opacity: enabled || AppPalette.of(context).accentGradient == null ? 1 : 0.4,
          child: Material(
            color: enabled ? AppPalette.of(context).accent : AppPalette.of(context).accent.withValues(alpha: 0.4),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(gradient: AppPalette.of(context).accentGradient),
              child: InkWell(
                onTap: onPressed,
                child: const SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(LucideIcons.send, size: 22, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown instead of the composer when the contact is blocked.
class BlockedBar extends StatelessWidget {
  const BlockedBar({super.key, required this.onUnblock});

  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      color: p.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 11, 8, 11),
          child: Row(
            children: <Widget>[
              Icon(LucideIcons.ban, size: 20, color: p.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.youBlockedThisPerson,
                  style: AppTextStyles.chatPreview.copyWith(color: p.textSecondary),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                onPressed: onUnblock,
                child: Text(l10n.unblock2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
