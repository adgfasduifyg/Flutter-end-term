import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';

/// Frame 09 "Tạo mới": new private chat, and (module 4) new group, join a
/// group with its key, new channel, follow a channel.
Future<void> showCreateSheet(BuildContext context) {
  final navigator = Navigator.of(context);
  return showChatSheet<void>(
    context,
    (sheetContext) => _CreateSheet(
      onPick: (route) {
        Navigator.of(sheetContext).pop();
        navigator.pushNamed(route);
      },
    ),
  );
}

class _CreateSheet extends StatelessWidget {
  const _CreateSheet({required this.onPick});

  /// Closes the sheet and opens the route.
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget divider() => Divider(height: 1, indent: 74, color: p.divider);
    return SafeArea(
      top: false,
      // Scrolls when taller than the screen (landscape, large font size).
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SheetHandle(),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 12, 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.newText,
                      style: AppTextStyles.largeTitle.copyWith(color: p.textPrimary),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(LucideIcons.x, size: 24, color: p.textSecondary),
                  ),
                ],
              ),
            ),
            SheetEntry(
              icon: LucideIcons.user,
              color: AppColors.warning,
              title: l10n.newMessage,
              subtitle: l10n.pasteTheOtherPersonSPublic,
              onTap: () => onPick(AppRoutes.newChat),
            ),
            SheetEntry(
              key: const Key('create-new-group'),
              icon: LucideIcons.users,
              color: AppPalette.of(context).accent,
              title: l10n.newGroup,
              subtitle: l10n.nameTheGroupAndAddMembers,
              onTap: () => onPick(AppRoutes.newGroup),
            ),
            divider(),
            SheetEntry(
              key: const Key('create-join-group'),
              icon: LucideIcons.key,
              color: AppColors.success,
              title: l10n.joinWithAGroupKey,
              subtitle: l10n.enterTheKeyOrScanThe,
              onTap: () => onPick(AppRoutes.joinGroup),
            ),
            divider(),
            SheetEntry(
              key: const Key('create-new-channel'),
              icon: LucideIcons.megaphone,
              color: const Color(0xFFAF52DE),
              title: l10n.newChannel,
              subtitle: l10n.createYourOwnChannel,
              onTap: () => onPick(AppRoutes.newChannel),
            ),
            divider(),
            SheetEntry(
              key: const Key('create-follow-channel'),
              icon: LucideIcons.rss,
              color: const Color(0xFF5856D6),
              title: l10n.followAChannel,
              subtitle: l10n.scanAChannelQrCodeTo,
              onTap: () => onPick(AppRoutes.followChannel),
            ),
          ],
        ),
      ),
    );
  }
}
