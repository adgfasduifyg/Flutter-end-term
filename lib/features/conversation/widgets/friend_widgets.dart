import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/dialog_insets.dart';
import '../../../domain/chat_models.dart';
import '../../../l10n/l10n.dart';

/// Module 6: thanh phía trên ô nhập tin khi người kia đã gửi lời mời kết
/// bạn: "Minh muốn kết bạn để gửi file cho nhau" cùng hai nút "Từ chối" và
/// "Đồng ý".
class FriendRequestBar extends StatelessWidget {
  const FriendRequestBar({
    super.key,
    required this.peerName,
    required this.onAccept,
    required this.onDecline,
  });

  final String peerName;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      key: const Key('friend-request-bar'),
      color: p.background,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
      child: Row(
        children: <Widget>[
          Icon(LucideIcons.userPlus, size: 20, color: AppPalette.of(context).accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.wantsToBeFriendsToSend2(peerName),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.chatPreview.copyWith(color: p.textPrimary),
            ),
          ),
          TextButton(
            key: const Key('friend-bar-decline'),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              foregroundColor: p.textSecondary,
            ),
            onPressed: onDecline,
            child: Text(l10n.decline),
          ),
          FilledButton(
            key: const Key('friend-bar-accept'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(44, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius)),
            ),
            onPressed: onAccept,
            child: Text(l10n.accept),
          ),
        ],
      ),
    );
  }
}

/// Module 6: bấm kẹp giấy khi chưa là bạn bè. Giải thích rằng chỉ bạn bè mới
/// gửi file cho nhau được và đưa nút phù hợp: "Gửi lời mời kết bạn" (chưa có
/// gì), "Đồng ý kết bạn" (người kia đã mời), hoặc chỉ "Đóng" (đã mời, đang
/// chờ). Trả về true khi người dùng bấm nút chính.
Future<bool> showFriendsOnlyDialog(
  BuildContext context, {
  required String peerName,
  required FriendState state,
}) async {
  final (message, action) = switch (state) {
    FriendState.none => (
      l10n.onlyFriendsCanSendEachOther2(peerName, peerName),
      l10n.sendFriendRequest,
    ),
    FriendState.requestReceived => (
      l10n.sentYouAFriendRequestAccept(peerName),
      l10n.acceptFriendRequest,
    ),
    FriendState.requestSent => (l10n.youSentAFriendRequestWhen(peerName), null),
    FriendState.friends => ('', null),
  };
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      insetPadding: dialogInsetPadding(context),
      title: Text(l10n.filesGoToFriendsOnly),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(action == null ? l10n.close : l10n.cancel),
        ),
        if (action != null)
          TextButton(
            key: const Key('friends-only-action'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
      ],
    ),
  );
  return result ?? false;
}
