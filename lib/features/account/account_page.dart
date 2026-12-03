import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/grouped_card.dart';
import '../../domain/services.dart';
import 'widgets/account_widgets.dart';
import 'widgets/nickname_dialog.dart';
import '../../l10n/l10n.dart';

/// Screen 17 "Tài khoản": the user's own avatar, name, nickname and public
/// key. No account exists: the key pair on this phone is the identity.
/// Module 3: "Mã QR của tôi" and "Quét mã QR" open the QR page (screens 18-19).
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  /// "npub1q8x4k2m9vd…haha7f3a": start and end of the key, like Figma.
  static String shortNpub(String npub) {
    if (npub.length <= 26) return npub;
    return '${npub.substring(0, 15)}…${npub.substring(npub.length - 8)}';
  }

  Future<void> _editNickname(IdentityService identity) async {
    final result = await showNicknameDialog(
      context,
      current: identity.nickname.value ?? '',
      defaultName: identity.anonName,
    );
    if (result == null) return;
    final nickname = result.trim();
    await identity.setNickname(nickname.isEmpty ? null : nickname);
  }

  Future<void> _copyNpub(IdentityService identity) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: identity.npub));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.publicKeyCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    final identity = AppScope.of(context).identity;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: base.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: p.groupedBackground,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: p.groupedBackground,
        // Replaces the Material 3 body style (letter spacing, line height)
        // that would leak into AppTextStyles: Figma uses neither.
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                AccountTopBar(
                  title: l10n.account,
                  icon: LucideIcons.chevronLeft,
                  onBack: () => Navigator.maybePop(context),
                ),
                Expanded(
                  child: identity.hasIdentity
                      ? ValueListenableBuilder<String?>(
                          valueListenable: identity.nickname,
                          builder: (context, nickname, _) => _content(context, identity, nickname),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, IdentityService identity, String? nickname) {
    final p = AppPalette.of(context);
    final nick = nickname?.trim();
    final name = (nick == null || nick.isEmpty) ? identity.anonName : nick;
    return ListView(
      padding: EdgeInsets.only(top: 22, bottom: MediaQuery.paddingOf(context).bottom + 24),
      children: <Widget>[
        Center(
          child: ContactAvatar(
            publicKeyHex: identity.publicKeyHex,
            name: name,
            size: 96,
            icon: LucideIcons.user,
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '@$name',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.profileName.copyWith(color: p.textPrimary),
          ),
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.anonymousNoSignUp,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: p.textSecondary),
          ),
        ),
        const SizedBox(height: 5),
        SectionHeader(l10n.nickname),
        GroupedCard(
          children: <Widget>[
            AccountFieldRow(
              value: name,
              icon: LucideIcons.penLine,
              tooltip: l10n.changeNickname,
              onTap: () => _editNickname(identity),
            ),
          ],
        ),
        AccountHint(l10n.yourNicknameIsShownToOthers),
        SectionHeader(l10n.publicKey),
        GroupedCard(
          children: <Widget>[
            Semantics(
              label: l10n.publicKey2(identity.npub),
              child: AccountFieldRow(
                value: shortNpub(identity.npub),
                icon: LucideIcons.copy,
                tooltip: l10n.copyPublicKey,
                onTap: () => _copyNpub(identity),
              ),
            ),
          ],
        ),
        AccountHint(l10n.thisKeyIsYourIdentityNo),
        const SizedBox(height: 24),
        GroupedCard(
          children: <Widget>[
            _qrRow(context, LucideIcons.qrCode, l10n.myQrCode, QrPageArgs.myCodeTab),
            _qrRow(context, LucideIcons.scan, l10n.scanQrCode, QrPageArgs.scanTab),
          ],
        ),
      ],
    );
  }

  /// A row that opens the QR page on [tab].
  static Widget _qrRow(BuildContext context, IconData icon, String title, int tab) {
    return Semantics(
      button: true,
      child: PlainTextStyle(
        child: GroupedRow(
          icon: icon,
          title: title,
          trailing: Icon(LucideIcons.chevronRight, size: 22, color: chevronColor(context)),
          onTap: () => Navigator.pushNamed(context, AppRoutes.qr, arguments: QrPageArgs(tab: tab)),
        ),
      ),
    );
  }
}
