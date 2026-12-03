import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/haha_logo.dart';
import 'widgets/settings_widgets.dart';
import '../../l10n/l10n.dart';

/// "Giới thiệu" tab (frames 20, 21): what Haha is and how to use it.
///
/// 28/11/2026: groups, channels and direct files are all in this version, so
/// "Nhóm chat riêng tư" is no longer dimmed with "Sắp có"; "Cách dùng" also
/// tells how to reply and react.
class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(l10n.aboutHaha),
        GroupedCard(
          children: <Widget>[
            Column(
              children: <Widget>[
                SettingsRow(
                  alignTop: true,
                  leading: RowIcon(LucideIcons.globe),
                  title: l10n.messagingOverTheInternet,
                  subtitle: l10n.messagesGoThroughTheNostrNetwork,
                ),
                SettingsRow(
                  alignTop: true,
                  leading: RowIcon(LucideIcons.hash),
                  title: l10n.privateGroupChats,
                  subtitle: l10n.createGroupsInviteFriendsWithThe,
                ),
                SettingsRow(
                  alignTop: true,
                  leading: RowIcon(LucideIcons.megaphone),
                  title: l10n.aboutPublicChannels,
                  subtitle: l10n.aboutPublicChannelsText,
                ),
                SettingsRow(
                  alignTop: true,
                  leading: RowIcon(LucideIcons.paperclip),
                  title: l10n.aboutDirectFiles,
                  subtitle: l10n.aboutDirectFilesText,
                ),
                SettingsRow(
                  alignTop: true,
                  leading: RowIcon(LucideIcons.lock),
                  title: l10n.endToEndEncryption,
                  subtitle: l10n.privateMessagesAreEncryptedOnlyYou,
                ),
                SettingsRow(
                  alignTop: true,
                  leading: RowIcon(LucideIcons.eyeOff),
                  title: l10n.noTracking,
                  subtitle: l10n.noAccountNoPhoneNumberNo,
                ),
              ],
            ),
          ],
        ),
        SectionHeader(l10n.howToUse),
        GroupedCard(
          children: <Widget>[
            Column(
              children: <Widget>[
                SettingsRow(
                  verticalPadding: 13,
                  leading: RowIcon(LucideIcons.squarePen),
                  title: l10n.tapThePenButtonToWrite,
                ),
                SettingsRow(
                  verticalPadding: 13,
                  leading: RowIcon(LucideIcons.user),
                  title: l10n.tapThePersonIconToSee,
                ),
                SettingsRow(
                  verticalPadding: 13,
                  leading: RowIcon(LucideIcons.circleAlert),
                  title: l10n.tapTheRedToResendA,
                ),
                SettingsRow(
                  verticalPadding: 13,
                  leading: RowIcon(LucideIcons.reply),
                  title: l10n.tipHoldMessage,
                ),
                SettingsRow(
                  verticalPadding: 13,
                  leading: HahaLogo(size: 24, tail: false),
                  title: l10n.tapTheLogo3TimesTo,
                  titleColor: AppColors.danger,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 74),
        const SettingsFooter(),
      ],
    );
  }
}
