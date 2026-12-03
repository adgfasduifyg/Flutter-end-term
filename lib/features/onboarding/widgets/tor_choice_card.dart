import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';

/// Module 5: lựa chọn "Kết nối qua mạng Tor" ở bước 1 của lần mở đầu, trước
/// khi Haha kết nối tới bất kỳ relay nào. Đổi được sau trong Cài đặt >
/// "Mạng Tor". Tor chỉ dùng cho relay Nostr (tin nhắn); file đi thẳng giữa
/// hai máy (module 7), Haha hỏi trước từng file khi Tor bật.
class TorChoiceCard extends StatelessWidget {
  const TorChoiceCard({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
      child: Material(
        color: p.field,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        clipBehavior: Clip.antiAlias,
        child: MergeSemantics(
          child: InkWell(
            key: const Key('onboarding-tor'),
            onTap: enabled ? () => onChanged(!value) : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  Icon(LucideIcons.shield, size: 24, color: AppPalette.of(context).accent),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          l10n.connectThroughTheTorNetwork,
                          style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.onlyMessagesGoThroughTorHides,
                          style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Giống nút gạt của Cài đặt (rãnh 51x31, núm trắng).
                  SizedBox(
                    width: 51,
                    height: 31,
                    child: OverflowBox(
                      minWidth: 59,
                      maxWidth: 59,
                      minHeight: 39,
                      maxHeight: 39,
                      child: CupertinoSwitch(
                        value: value,
                        onChanged: enabled ? onChanged : null,
                        activeTrackColor: AppPalette.of(context).accent,
                        inactiveTrackColor: p.divider,
                        thumbColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
