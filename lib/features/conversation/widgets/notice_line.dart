import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/time_format.dart';
import '../../../domain/chat_models.dart';
import '../../../domain/chat_notice.dart';
import '../../../domain/message_status.dart';
import 'conversation_parts.dart';
import '../../../l10n/l10n.dart';

/// Module 3: dòng thông báo giữa màn chat thay cho bong bóng tin nhắn, ví dụ
/// "Bạn đã xác nhận khoá của Minh" hoặc "Lan đã xác nhận khoá của bạn".
/// Module 6: cũng là các dòng bạn bè ("Lan muốn kết bạn với bạn"...), với
/// biểu tượng người.
///
/// Cùng kiểu với viên "Hôm nay" (nền xám, bo góc 40), thêm biểu tượng khiên
/// màu xanh lá, giờ gửi và, với thông báo của mình, dấu tích như tin nhắn:
/// đồng hồ = đang gửi, 1 tích = relay đã nhận, 2 tích = máy người kia đã
/// nhận, dấu đỏ = lỗi. Thông báo bị lỗi thì chạm vào để gửi lại ([onRetry]).
class NoticeLine extends StatelessWidget {
  const NoticeLine({super.key, required this.message, required this.peerName, this.onRetry});

  final ChatMessage message;

  /// Tên người kia, như ở đầu màn chat.
  final String peerName;

  /// Gửi lại thông báo bị lỗi. Null: chạm vào không làm gì.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final text = chatNoticeLine(message.notice, fromMe: message.fromMe, peerName: peerName);
    final failed = message.fromMe && message.status.canRetry;
    final style = AppTextStyles.listTime.copyWith(
      color: p.textSecondary,
      fontWeight: FontWeight.w500,
    );
    final time = TimeFormat.clock(message.createdAt);
    final status = message.fromMe ? MessageTick.labelFor(message.status) : null;
    final pill = Container(
      // Chiều cao tối thiểu như viên "Hôm nay"; cao thêm khi chữ lớn hoặc
      // câu dài phải xuống dòng.
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: p.bubbleIn,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(_iconOf(message.notice), size: 15, color: _colorOf(message.notice, p)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
          const SizedBox(width: 8),
          Text(time, style: style.copyWith(fontWeight: FontWeight.w400)),
          if (message.fromMe) ...<Widget>[
            const SizedBox(width: 4),
            MessageTick(status: message.status, size: 13, pendingColor: p.textSecondary),
          ],
        ],
      ),
    );
    return Semantics(
      // Đọc một câu: "Bạn đã xác nhận khoá của Minh, 09:41, Đã nhận".
      label: <String>[text, time, ?status].join(', '),
      button: failed && onRetry != null,
      hint: failed && onRetry != null ? l10n.tapToResend : null,
      excludeSemantics: true,
      child: Center(
        child: Padding(
          // Không sát mép màn hình khi câu dài.
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: failed && onRetry != null
              ? Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: ValueKey<String>('notice-retry-${message.messageId}'),
                    onTap: onRetry,
                    borderRadius: BorderRadius.circular(AppDimens.radius),
                    child: pill,
                  ),
                )
              : pill,
        ),
      ),
    );
  }
}

IconData _iconOf(ChatNotice notice) => switch (notice) {
  ChatNotice.friendRequest => LucideIcons600.userPlus,
  ChatNotice.friendAccepted => LucideIcons600.userCheck,
  ChatNotice.friendRemoved => LucideIcons600.userMinus,
  ChatNotice.friendDeclined || ChatNotice.friendRequestCancelled => LucideIcons600.userX,
  ChatNotice.keyConfirmed || ChatNotice.none => LucideIcons600.shieldCheck,
};

Color _colorOf(ChatNotice notice, AppPalette p) => switch (notice) {
  ChatNotice.friendRequest => AppColors.accent,
  ChatNotice.friendAccepted || ChatNotice.keyConfirmed || ChatNotice.none => AppColors.success,
  ChatNotice.friendRemoved ||
  ChatNotice.friendDeclined ||
  ChatNotice.friendRequestCancelled => p.textSecondary,
};
