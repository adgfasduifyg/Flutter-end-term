import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/dialog_insets.dart';
import '../../core/widgets/grouped_card.dart';
import '../../domain/app_icon.dart';
import 'widgets/app_icon_preview.dart';
import '../../l10n/l10n.dart';

/// Module 9: màn "Biểu tượng ứng dụng" (mở từ Cài đặt > Tuỳ chọn): chọn tên
/// và biểu tượng của Haha trên màn hình chính: Haha, Notepad, Weather,
/// Calendar hoặc Recorder. Hỏi lại trước khi đổi.
class AppIconPage extends StatelessWidget {
  const AppIconPage({super.key});

  Future<void> _choose(BuildContext context, AppIcon icon) async {
    final service = AppScope.of(context).appIcon;
    if (service.current.value == icon) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: dialogInsetPadding(dialogContext),
        icon: AppIconPreview(icon: icon, size: 56),
        title: Text(icon == AppIcon.haha ? l10n.switchBackToHaha : l10n.switchTo(icon.label)),
        content: Text(l10n.onTheHomeScreenHahaWill(icon.label, icon.label)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('app-icon-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.switchText),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await service.setIcon(icon);
      messenger.showSnackBar(SnackBar(content: Text(l10n.switchedTo(icon.label))));
    } on StateError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotChangeTheIconTry)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.groupedBackground,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
    final note = AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.groupedBackground,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _TopBar(),
              Expanded(
                child: ValueListenableBuilder<AppIcon>(
                  valueListenable: s.appIcon.current,
                  builder: (context, current, _) => ListView(
                    padding: const EdgeInsets.only(bottom: 28),
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(34, 10, 34, 0),
                        child: Text(l10n.changeHahaSNameAndIcon, style: note),
                      ),
                      SectionHeader(l10n.shownOnTheHomeScreenAs),
                      GroupedCard(
                        dividerIndent: 76,
                        children: <Widget>[
                          for (final icon in AppIcon.values)
                            _IconRow(
                              icon: icon,
                              selected: icon == current,
                              onTap: () => _choose(context, icon),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(34, 14, 34, 0),
                        child: Text(l10n.notificationsAndAndroidSettingsAppsStill, style: note),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2, right: 16),
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: l10n.back,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(LucideIcons.chevronLeft, size: 28, color: AppPalette.of(context).accent),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.appIcon,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  const _IconRow({required this.icon, required this.selected, required this.onTap});

  final AppIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '${icon.label}, ${icon.description}',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey<String>('app-icon-${icon.name}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: <Widget>[
              AppIconPreview(icon: icon, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(icon.label, style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      icon.description,
                      style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(LucideIcons.check, size: 22, color: AppPalette.of(context).accent)
              else
                const SizedBox(width: 22),
            ],
          ),
        ),
      ),
    );
  }
}
