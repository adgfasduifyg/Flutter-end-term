import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_actions.dart';
import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/dialog_insets.dart';
import '../../core/widgets/grouped_card.dart';
import '../../domain/app_icon.dart';
import '../../domain/chat_models.dart';
import '../../domain/color_theme.dart';
import '../../domain/relay_models.dart';
import '../lock/lock_screen.dart';
import 'widgets/color_theme_widgets.dart';
import 'widgets/settings_widgets.dart';
import '../../l10n/l10n.dart';

/// "Cài đặt" tab (frames 22, 23): theme, language, background mode,
/// notification privacy, Tor, permissions, connection status and the data
/// wipe. Module 5: the "Mạng Tor" toggle of the Figma file reconnects every
/// relay through Tor, and "Relay đang dùng" opens the read-only relay list.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  static const List<ThemeMode> _themeModes = <ThemeMode>[
    ThemeMode.system,
    ThemeMode.light,
    ThemeMode.dark,
  ];

  static const List<String> _languages = <String>[AppLanguage.vietnamese, AppLanguage.english];

  static String _languageLabel(String code) => switch (code) {
    AppLanguage.english => l10n.languageEnglish,
    _ => l10n.languageVietnamese,
  };

  /// "Ngôn ngữ ứng dụng": Tiếng Việt or English (no "follow the phone"
  /// option, user decision of 26/11/2026).
  static Future<void> _chooseLanguage(BuildContext context, String current) async {
    final settings = AppScope.of(context).settings;
    final picked = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        key: const Key('language-dialog'),
        title: Text(l10n.appLanguage),
        children: <Widget>[
          for (final code in _languages)
            SimpleDialogOption(
              key: Key('language-$code'),
              onPressed: () => Navigator.of(dialogContext).pop(code),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(_languageLabel(code))),
                  if (code == current) Icon(LucideIcons.check, size: 20, color: AppPalette.of(context).accent),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked != null && picked != current) await settings.setLanguage(picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(l10n.appearance),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(AppDimens.radius),
            ),
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: s.settings.themeMode,
              builder: (context, mode, _) => SegmentedPill(
                labels: <String>[l10n.system, l10n.light, l10n.dark],
                selected: _themeModes.indexOf(mode),
                trackColor: p.field,
                hitPadding: const EdgeInsets.all(10),
                onChanged: (i) => s.settings.setThemeMode(_themeModes[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Module 10: colour theme (solid colour or gradient).
        GroupedCard(
          children: <Widget>[
            ValueListenableBuilder<ColorTheme>(
              valueListenable: s.settings.colorTheme,
              builder: (context, theme, _) => SettingsRow(
                key: const Key('settings-color-theme'),
                leading: const RowIcon(LucideIcons.palette),
                title: l10n.colorTheme,
                onTap: () => Navigator.pushNamed(context, AppRoutes.colorTheme),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ThemeSwatch(theme: theme, size: 24),
                    const SizedBox(width: 6),
                    Icon(LucideIcons.chevronRight, size: 22, color: chevronColor(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
        SectionHeader(l10n.language),
        GroupedCard(
          children: <Widget>[
            ValueListenableBuilder<String>(
              valueListenable: s.settings.language,
              builder: (context, language, _) => SettingsRow(
                key: const Key('settings-language'),
                leading: const RowIcon(LucideIcons.languages),
                title: l10n.appLanguage,
                onTap: () => _chooseLanguage(context, language),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _languageLabel(language),
                      style: AppTextStyles.link.copyWith(color: AppPalette.of(context).accent),
                    ),
                    const SizedBox(width: 6),
                    Icon(LucideIcons.chevronsUpDown, size: 18, color: AppPalette.of(context).accent),
                  ],
                ),
              ),
            ),
          ],
        ),
        SectionHeader(l10n.security),
        const _SecuritySection(),
        SectionHeader(l10n.options),
        GroupedCard(
          children: <Widget>[
            Column(
              children: <Widget>[
                ValueListenableBuilder<bool>(
                  valueListenable: s.settings.backgroundEnabled,
                  builder: (context, on, _) => MergeSemantics(
                    child: SettingsRow(
                      leading: const RowIcon(LucideIcons.smartphone),
                      title: l10n.background,
                      subtitle: l10n.keepTheRelayConnectionWhenThe,
                      trailing: SettingsToggle(value: on, onChanged: (v) => _setBackground(s, v)),
                      onTap: () => _setBackground(s, !on),
                    ),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: s.settings.hideNotificationContent,
                  builder: (context, on, _) => MergeSemantics(
                    child: SettingsRow(
                      leading: const RowIcon(LucideIcons.bell),
                      title: l10n.notifications,
                      subtitle: l10n.hideMessageContentOnTheLock,
                      trailing: SettingsToggle(
                        value: on,
                        onChanged: s.settings.setHideNotificationContent,
                      ),
                      onTap: () => s.settings.setHideNotificationContent(!on),
                    ),
                  ),
                ),
                // Module 5: "Mạng Tor"; the dot after the title shows Tor's state.
                ListenableBuilder(
                  listenable: Listenable.merge(<Listenable>[s.settings.useTor, s.relays.overview]),
                  builder: (context, _) {
                    final on = s.settings.useTor.value;
                    final tor = s.relays.overview.value.torState;
                    return MergeSemantics(
                      child: SettingsRow(
                        key: const Key('settings-tor'),
                        leading: const RowIcon(LucideIcons.shield),
                        title: l10n.torNetwork,
                        titleBadge: on ? _TorDot(state: tor) : null,
                        subtitle: l10n.messagesGoThroughTorToHide,
                        trailing: SettingsToggle(value: on, onChanged: s.relays.setUseTor),
                        onTap: () => s.relays.setUseTor(!on),
                      ),
                    );
                  },
                ),
                // Module 9: the name and icon on the home screen.
                ValueListenableBuilder<AppIcon>(
                  valueListenable: s.appIcon.current,
                  builder: (context, icon, _) => MergeSemantics(
                    child: SettingsRow(
                      key: const Key('settings-app-icon'),
                      leading: const RowIcon(LucideIcons.venetianMask),
                      title: l10n.appIcon,
                      subtitle: icon == AppIcon.haha
                          ? l10n.disguiseAsNotepadWeatherCalendarOr
                          : l10n.showingAsOnTheHomeScreen(icon.label),
                      trailing: Icon(
                        LucideIcons.chevronRight,
                        size: 22,
                        color: chevronColor(context),
                      ),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.appIcon),
                    ),
                  ),
                ),
                // Block system: everyone the user blocked, and block by key.
                StreamBuilder<List<BlockedPerson>>(
                  stream: s.chats.watchBlockedUsers(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.length ?? 0;
                    return MergeSemantics(
                      child: SettingsRow(
                        key: const Key('settings-blocked'),
                        leading: const RowIcon(LucideIcons.ban),
                        title: l10n.blockedUsers,
                        subtitle: count == 0
                            ? l10n.nobodyBlockedBlockAKeyTo
                            : l10n.notReceivingMessagesFilesAndInvites(count),
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          size: 22,
                          color: chevronColor(context),
                        ),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.blockedUsers),
                      ),
                    );
                  },
                ),
                SettingsRow(
                  leading: const RowIcon(LucideIcons.shieldCheck),
                  title: l10n.appPermissions,
                  subtitle: l10n.checkTheNotificationAndBackgroundPermissions,
                  trailing: Icon(LucideIcons.chevronRight, size: 22, color: chevronColor(context)),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.permissionRecheck),
                ),
              ],
            ),
          ],
        ),
        SectionHeader(l10n.status),
        ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            s.messaging.connectionStatus,
            s.relays.overview,
          ]),
          builder: (context, _) {
            final overview = s.relays.overview.value;
            final (color, title, subtitle) = _statusTexts(
              s.messaging.connectionStatus.value,
              overview,
            );
            return GroupedCard(
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Semantics(
                      liveRegion: true,
                      child: SettingsRow(
                        leading: StatusDot(color: color),
                        title: title,
                        subtitle: subtitle,
                      ),
                    ),
                    // Module 5: the relays Haha chose; module 8: plus the user's own.
                    MergeSemantics(
                      child: SettingsRow(
                        key: const Key('settings-relays'),
                        leading: const RowIcon(LucideIcons.server),
                        title: l10n.relaysInUse,
                        subtitle: l10n.hahaPicksThemEveryWeekYou,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              '${overview.connectedCount}/${overview.relays.length}',
                              style: AppTextStyles.rowSubtitle.copyWith(
                                color: AppPalette.of(context).textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(LucideIcons.chevronRight, size: 22, color: chevronColor(context)),
                          ],
                        ),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.relays),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        GroupedCard(
          children: <Widget>[
            SettingsRow(
              leading: const RowIcon(LucideIcons.trash, color: AppColors.danger),
              title: l10n.deleteAllData2,
              titleColor: AppColors.danger,
              subtitle: l10n.sameAsTappingTheLogo3,
              onTap: () => _confirmWipe(context),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const SettingsFooter(),
      ],
    );
  }

  /// Saves the choice, then starts or stops the foreground service.
  static Future<void> _setBackground(AppServices s, bool on) async {
    await s.settings.setBackgroundEnabled(on);
    try {
      if (on) {
        await s.background.start();
      } else {
        await s.background.stop();
      }
    } catch (_) {
      // The choice is saved; the service follows it on the next launch.
    }
  }

  /// Dot color, title and subtitle of the status row. Module 5: while the
  /// user chose Tor, says when Tor itself is still starting or failed.
  static (Color, String, String) _statusTexts(ConnectionStatus status, RelayOverview relays) {
    if (relays.viaTor && status != ConnectionStatus.connected) {
      switch (relays.torState) {
        case TorState.starting:
          return (AppColors.warning, l10n.connectingToTheTorNetwork, l10n.theFirstTimeCanTakeA);
        case TorState.failed:
          return (AppColors.danger, l10n.cannotReachTheTorNetwork, l10n.hahaWillTryAgainByItself);
        case TorState.on:
        case TorState.off:
          break;
      }
    }
    switch (status) {
      case ConnectionStatus.connected:
        return (
          AppColors.success,
          l10n.connected,
          relays.viaTor ? l10n.torIsHidingYourIpAddress : l10n.receivingMessagesOverTheNostrNetwork,
        );
      case ConnectionStatus.connecting:
        return (
          AppColors.warning,
          l10n.connecting,
          relays.viaTor
              ? l10n.connectingToTheNostrNetworkThrough
              : l10n.connectingToTheNostrNetwork,
        );
      case ConnectionStatus.offline:
        return (AppColors.danger, l10n.disconnected, l10n.checkWiFiOrMobileData);
    }
  }

  /// Asks for confirmation, then deletes everything (same as the panic wipe).
  static Future<void> _confirmWipe(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // Scrolls in a short window (keyboard open in landscape, large font).
        scrollable: true,
        insetPadding: dialogInsetPadding(dialogContext),
        title: Text(l10n.deleteAllData),
        content: Text(l10n.yourSecretKeyYourIdentityAll),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await AppActions.panicWipe(context, confirm: false);
  }
}

/// Module 5: dot after "Mạng Tor" (Figma: green once Tor is ready).
class _TorDot extends StatelessWidget {
  const _TorDot({required this.state});

  final TorState state;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (state) {
      TorState.on => (AppColors.success, l10n.torIsReady),
      TorState.starting => (AppColors.warning, l10n.connectingToTheTorNetwork2),
      TorState.failed => (AppColors.danger, l10n.cannotReachTheTorNetwork),
      TorState.off => (AppColors.warning, l10n.waitingForTor),
    };
    return Semantics(
      label: label,
      child: StatusDot(color: color),
    );
  }
}

/// 26/11/2026: "BẢO MẬT": app lock (PIN, fingerprint / face) and the
/// screenshot block.
class _SecuritySection extends StatefulWidget {
  const _SecuritySection();

  @override
  State<_SecuritySection> createState() => _SecuritySectionState();
}

class _SecuritySectionState extends State<_SecuritySection> {
  bool? _biometricAvailable;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_biometricAvailable != null) return;
    _biometricAvailable = false;
    AppScope.of(context).lock.biometricAvailable().then((v) {
      if (mounted) setState(() => _biometricAvailable = v);
    });
  }

  void _snack(String text) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));

  Future<void> _toggleLock(bool on) async {
    final lock = AppScope.of(context).lock;
    if (on) {
      final pin = await showPinSetup(context);
      if (pin == null || !mounted) return;
      await lock.setPin(pin);
      _snack(l10n.lockOn);
    } else {
      if (!await confirmPin(context, lock) || !mounted) return;
      await lock.disableLock();
      _snack(l10n.lockOff);
    }
  }

  Future<void> _changePin() async {
    final lock = AppScope.of(context).lock;
    if (!await confirmPin(context, lock) || !mounted) return;
    final pin = await showPinSetup(context);
    if (pin == null || !mounted) return;
    await lock.setPin(pin);
    _snack(l10n.pinChanged);
  }

  @override
  Widget build(BuildContext context) {
    final lock = AppScope.of(context).lock;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        lock.lockEnabled,
        lock.biometricEnabled,
        lock.screenshotBlocked,
      ]),
      builder: (context, _) {
        final on = lock.lockEnabled.value;
        final bio = lock.biometricEnabled.value;
        final shot = lock.screenshotBlocked.value;
        final canBio = _biometricAvailable ?? false;
        return GroupedCard(
          children: <Widget>[
            MergeSemantics(
              child: SettingsRow(
                key: const Key('settings-app-lock'),
                leading: const RowIcon(LucideIcons.lock),
                title: l10n.settingsAppLock,
                subtitle: l10n.settingsAppLockSubtitle,
                trailing: SettingsToggle(value: on, onChanged: _toggleLock),
                onTap: () => _toggleLock(!on),
              ),
            ),
            if (on)
              SettingsRow(
                key: const Key('settings-change-pin'),
                leading: const RowIcon(LucideIcons.keyRound),
                title: l10n.settingsChangePin,
                onTap: _changePin,
              ),
            if (on)
              MergeSemantics(
                child: SettingsRow(
                  key: const Key('settings-biometric'),
                  leading: const RowIcon(LucideIcons.fingerprint),
                  title: l10n.settingsBiometric,
                  subtitle: canBio ? l10n.settingsBiometricSubtitle : l10n.settingsBiometricMissing,
                  enabled: canBio,
                  trailing: SettingsToggle(
                    value: bio && canBio,
                    onChanged: (v) {
                      if (canBio) lock.setBiometricEnabled(v);
                    },
                  ),
                  onTap: canBio ? () => lock.setBiometricEnabled(!bio) : null,
                ),
              ),
            MergeSemantics(
              child: SettingsRow(
                key: const Key('settings-screenshot-block'),
                leading: const RowIcon(LucideIcons.eyeOff),
                title: l10n.settingsScreenshotBlock,
                subtitle: l10n.settingsScreenshotBlockSubtitle,
                trailing: SettingsToggle(value: shot, onChanged: lock.setScreenshotBlocked),
                onTap: () => lock.setScreenshotBlocked(!shot),
              ),
            ),
          ],
        );
      },
    );
  }
}
