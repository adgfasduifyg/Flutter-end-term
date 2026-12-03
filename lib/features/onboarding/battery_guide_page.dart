import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/onboarding_layout.dart';
import '../../l10n/l10n.dart';

/// Screen 30: how to stop the phone's battery saver from closing Haha
/// (some brands ignore the standard exemption).
class BatteryGuidePage extends StatelessWidget {
  const BatteryGuidePage({super.key});

  static List<String> get _steps => <String>[
    l10n.openSettingsAppsHaha,
    l10n.chooseBatteryOrBatterySaver,
    l10n.chooseUnrestricted,
    l10n.turnOnAutoStartIfYour,
  ];

  Future<void> _openSettings(BuildContext context) async {
    try {
      await AppScope.of(context).permissions.openBatterySettings();
    } catch (_) {
      // Nothing to open on this phone: the steps above still apply.
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      child: PermissionLayout(
        label: l10n.guide,
        icon: LucideIcons200.batteryCharging,
        title: l10n.turnOffBatteryOptimization,
        body: l10n.somePhonesXiaomiOppoSamsungStill,
        extra: InfoCard(
          rows: <InfoRow>[
            for (var i = 0; i < _steps.length; i++)
              InfoRow(
                marker: RoundMarker(color: AppPalette.of(context).accent, number: i + 1),
                text: _steps[i],
              ),
          ],
        ),
        buttonLabel: l10n.openBatterySettings,
        onButton: () => _openSettings(context),
        secondaryLabel: l10n.done,
        onSecondary: () => Navigator.maybePop(context),
      ),
    );
  }
}
