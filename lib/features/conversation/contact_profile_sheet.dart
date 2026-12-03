import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../app/app_actions.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/display_name.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/dialog_insets.dart';
import '../../core/widgets/grouped_card.dart';
import '../../domain/chat_models.dart';
import 'npub_format.dart';
import 'safety_number.dart';
import 'widgets/conversation_parts.dart';
import '../../l10n/l10n.dart';

/// Frame 16 "Hồ sơ người liên hệ": opens the contact profile of [peerPubkey]
/// as a bottom sheet over the conversation.
Future<void> showContactProfileSheet(BuildContext context, {required String peerPubkey}) {
  return showRoundedSheet<void>(
    context,
    (_) => ContactProfileSheet(peerPubkey: peerPubkey),
    color: AppPalette.of(context).sheet,
  );
}

/// Avatar, name, npub (copy), safety number with the verified switch, and
/// rename / favorite / block / delete.
class ContactProfileSheet extends StatefulWidget {
  const ContactProfileSheet({super.key, required this.peerPubkey});

  final String peerPubkey;

  @override
  State<ContactProfileSheet> createState() => _ContactProfileSheetState();
}

class _ContactProfileSheetState extends State<ContactProfileSheet> {
  Stream<ContactDetails?>? _contact;
  List<String>? _safetyNumber;
  Timer? _copiedTimer;
  bool _copied = false;
  String? _error;

  String get _peer => widget.peerPubkey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_contact != null) return;
    final s = AppScope.of(context);
    _contact = s.chats.watchContact(_peer);
    try {
      _safetyNumber = safetyNumberGroups(s.identity.publicKeyHex, _peer);
    } catch (_) {
      _safetyNumber = null;
    }
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _error = null);
    try {
      await action();
    } catch (_) {
      if (mounted) setState(() => _error = l10n.thatDidNotWorkPleaseTry);
    }
  }

  Future<void> _copyNpub(String npub) async {
    await Clipboard.setData(ClipboardData(text: npub));
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _rename(ContactDetails contact) async {
    final chats = AppScope.of(context).chats;
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(
        initial: contact.localName ?? contact.peerNickname ?? '',
        hint: anonNameFor(_peer),
      ),
    );
    if (result == null) return;
    await _run(() => chats.renameContact(_peer, result.isEmpty ? null : result));
  }

  /// Module 3: turning "Đã xác minh" on also tells the contact ("... đã xác
  /// nhận khoá của bạn"); turning it off tells nobody.
  Future<void> _setVerified(bool value) async {
    final s = AppScope.of(context);
    await _run(
      () => value ? AppActions.confirmContactKey(s, _peer) : s.chats.setVerified(_peer, false),
    );
  }

  Future<void> _toggleBlock(ContactDetails contact) async {
    final chats = AppScope.of(context).chats;
    final name = contact.displayName;
    final block = !contact.isBlocked;
    final ok = await confirmContactAction(
      context,
      title: block ? l10n.block3(name) : l10n.unblock3(name),
      message: block ? l10n.youWillNoLongerGetMessages : l10n.youWillGetMessagesFromThis,
      confirmLabel: block ? l10n.block2 : l10n.unblock2,
      destructive: block,
    );
    if (!ok) return;
    await _run(() => chats.setBlocked(_peer, block));
  }

  /// Module 6: "Kết bạn", "Đồng ý", "Từ chối", "Rút lại lời mời", "Huỷ kết bạn".
  Future<void> _friendAction(ContactDetails contact, _FriendAction action) async {
    final messaging = AppScope.of(context).messaging;
    final name = contact.displayName;
    if (action == _FriendAction.remove) {
      final ok = await confirmContactAction(
        context,
        title: l10n.removeAsAFriend(name),
        message: l10n.youWillNoLongerBeAble(name),
        confirmLabel: l10n.removeFriend,
      );
      if (!ok) return;
    }
    await _run(() {
      switch (action) {
        case _FriendAction.request:
          return messaging.sendFriendRequest(_peer);
        case _FriendAction.accept:
          return messaging.acceptFriendRequest(_peer);
        case _FriendAction.decline:
          return messaging.declineFriendRequest(_peer);
        case _FriendAction.cancel:
        case _FriendAction.remove:
          return messaging.removeFriend(_peer);
      }
    });
  }

  Future<void> _delete(ContactDetails contact) async {
    final s = AppScope.of(context);
    final chats = s.chats;
    final navigator = Navigator.of(context);
    final friendly =
        contact.friendState == FriendState.friends ||
        contact.friendState == FriendState.requestSent;
    final ok = await confirmContactAction(
      context,
      title: l10n.deleteChat,
      message: l10n.allMessagesWithWillBeDeleted2(
        contact.displayName,
        friendly ? l10n.youWillAlsoNoLongerBe : '',
      ),
      confirmLabel: l10n.delete,
    );
    if (!ok) return;
    try {
      // Module 6: báo người kia (gửi một lần, không lưu) trước khi xoá.
      if (friendly) {
        try {
          await s.messaging.removeFriend(_peer, keepNotice: false);
        } catch (_) {
          // Không gửi được vẫn xoá: máy này không còn là bạn bè.
        }
      }
      await chats.deleteChat(_peer);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.couldNotDeleteTheChatPlease);
      return;
    }
    navigator.popUntil((route) => route.isFirst);
  }

  /// Module 6: các dòng của thẻ "Bạn bè" theo trạng thái hiện tại.
  List<Widget> _friendRows(ContactDetails contact) {
    final name = contact.displayName;
    switch (contact.friendState) {
      case FriendState.none:
        return <Widget>[
          GroupedRow(
            key: const Key('friend-request'),
            icon: LucideIcons.userPlus,
            title: l10n.addFriend,
            subtitle: l10n.onlyFriendsCanSendEachOther(name),
            onTap: () => _friendAction(contact, _FriendAction.request),
          ),
        ];
      case FriendState.requestSent:
        return <Widget>[
          GroupedRow(
            icon: LucideIcons.hourglass,
            title: l10n.friendRequestSent,
            subtitle: l10n.waitingForToAccept(name),
          ),
          GroupedRow(
            key: const Key('friend-cancel'),
            icon: LucideIcons.userX,
            iconColor: AppColors.danger,
            title: l10n.withdrawRequest,
            onTap: () => _friendAction(contact, _FriendAction.cancel),
          ),
        ];
      case FriendState.requestReceived:
        return <Widget>[
          GroupedRow(
            key: const Key('friend-accept'),
            icon: LucideIcons.userCheck,
            iconColor: AppColors.success,
            title: l10n.acceptFriendRequest,
            subtitle: l10n.wantsToBeFriendsToSend(name),
            onTap: () => _friendAction(contact, _FriendAction.accept),
          ),
          GroupedRow(
            key: const Key('friend-decline'),
            icon: LucideIcons.userX,
            iconColor: AppColors.danger,
            title: l10n.decline,
            onTap: () => _friendAction(contact, _FriendAction.decline),
          ),
        ];
      case FriendState.friends:
        return <Widget>[
          GroupedRow(
            icon: LucideIcons.userCheck,
            iconColor: AppColors.success,
            title: l10n.friends,
            subtitle: l10n.youCanSendFilesStraightTo,
          ),
          GroupedRow(
            key: const Key('friend-remove'),
            icon: LucideIcons.userMinus,
            iconColor: AppColors.danger,
            titleColor: AppColors.danger,
            title: l10n.removeFriend,
            onTap: () => _friendAction(contact, _FriendAction.remove),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DefaultTextStyle(
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 14,
          color: AppPalette.of(context).textPrimary,
        ),
        child: StreamBuilder<ContactDetails?>(
          stream: _contact,
          builder: (context, snapshot) {
            final contact = snapshot.data;
            if (contact == null) {
              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const SheetHandle(),
                      const SizedBox(height: 40),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const SizedBox(height: 120)
                      else
                        Text(
                          l10n.contactNotFound,
                          style: AppTextStyles.chatPreview.copyWith(
                            color: AppPalette.of(context).textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 10, bottom: 10),
                child: _buildContent(context, contact),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ContactDetails contact) {
    final p = AppPalette.of(context);
    final chats = AppScope.of(context).chats;
    final name = contact.displayName;
    final npub = contact.npub.isEmpty ? npubOf(_peer) : contact.npub;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SheetHandle(),
        const SizedBox(height: 16),
        Center(
          child: ContactAvatar(publicKeyHex: _peer, name: name, size: 84),
        ),
        const SizedBox(height: 10),
        // Name line (27) and npub line (29) as in Figma; the 44 px tap area of
        // the npub reaches up over the lower part of the name. With a large
        // font size both lines grow instead of overlapping.
        Stack(
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.profileName.copyWith(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Text 4 px under the name and 8 px above the bottom.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: _NpubText(npub: npub, copied: _copied),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 44,
              child: _NpubTapArea(onCopy: () => _copyNpub(npub)),
            ),
          ],
        ),
        Center(child: _VerifiedPill(verified: contact.isVerified)),
        if (_safetyNumber != null) ...<Widget>[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(34, 0, 34, 6),
            child: Text(
              l10n.safetyNumber,
              style: AppTextStyles.sectionHeader.copyWith(
                color: p.textSecondary,
                letterSpacing: 0.52,
              ),
            ),
          ),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Text(
                    formatSafetyNumber(_safetyNumber!),
                    key: const Key('safety-number'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.fieldValue.copyWith(
                      color: p.textPrimary,
                      fontWeight: FontWeight.w500,
                      height: 24 / 16,
                      letterSpacing: 0.64,
                      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Divider(height: 1, indent: 18, endIndent: 18, color: p.divider),
                GroupedRow(
                  icon: LucideIcons.shieldCheck,
                  iconColor: contact.isVerified ? AppColors.success : AppPalette.of(context).accent,
                  title: l10n.verified,
                  subtitle: l10n.turnOnWhenThisNumberMatches(name),
                  onTap: () => _setVerified(!contact.isVerified),
                  trailing: Semantics(
                    label: l10n.verified,
                    child: Switch(value: contact.isVerified, onChanged: _setVerified),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
        // Module 6: bạn bè.
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(34, 0, 34, 6),
          child: Text(
            l10n.friends2,
            style: AppTextStyles.sectionHeader.copyWith(
              color: p.textSecondary,
              letterSpacing: 0.52,
            ),
          ),
        ),
        _Card(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(key: const Key('friend-card'), children: _friendRows(contact)),
        ),
        const SizedBox(height: 16),
        _Card(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: <Widget>[
              GroupedRow(
                icon: LucideIcons.pencil,
                title: l10n.rename,
                onTap: () => _rename(contact),
              ),
              GroupedRow(
                icon: LucideIcons.star,
                title: contact.isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
                onTap: () => _run(() => chats.setFavorite(_peer, !contact.isFavorite)),
              ),
              GroupedRow(
                icon: LucideIcons.ban,
                iconColor: AppColors.danger,
                titleColor: contact.isBlocked ? null : AppColors.danger,
                title: contact.isBlocked ? l10n.unblock4(name) : l10n.block4(name),
                onTap: () => _toggleBlock(contact),
              ),
              GroupedRow(
                icon: LucideIcons.trash2,
                iconColor: AppColors.danger,
                titleColor: AppColors.danger,
                title: l10n.deleteChat2,
                onTap: () => _delete(contact),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(34, 12, 34, 0),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: AppTextStyles.rowSubtitle.copyWith(color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}

/// Module 6: các nút của thẻ "Bạn bè".
enum _FriendAction { request, accept, decline, cancel, remove }

/// Rounded white (dark gray) card with side margins.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Material(
        color: AppPalette.of(context).card,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Short npub with the copy icon; shows "Đã sao chép" for a moment.
class _NpubText extends StatelessWidget {
  const _NpubText({required this.npub, required this.copied});

  final String npub;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // Read through the tap area above it.
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: Text(
              copied ? l10n.copied : shortNpub(npub),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: copied ? AppColors.success : p.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            copied ? LucideIcons600.check : LucideIcons600.copy,
            size: 16,
            color: copied ? AppColors.success : AppPalette.of(context).accent,
          ),
        ],
      ),
    );
  }
}

/// 44 px tap area over the npub line (and the lower part of the name).
class _NpubTapArea extends StatelessWidget {
  const _NpubTapArea({required this.onCopy});

  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: l10n.copyPublicKey,
      excludeSemantics: true,
      child: InkWell(
        key: const Key('copy-npub'),
        onTap: onCopy,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
    );
  }
}

/// "Đã xác minh" (green) or "Chưa xác minh" (gray) pill.
class _VerifiedPill extends StatelessWidget {
  const _VerifiedPill({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = verified ? AppColors.success : p.textSecondary;
    final background = verified ? (dark ? verifiedSurfaceDark : AppColors.successSurface) : p.card;
    return Container(
      // A minimum height: the pill grows with a large font size.
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            verified ? LucideIcons600.shieldCheck : LucideIcons600.shield,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            verified ? l10n.verified : l10n.notVerified,
            style: AppTextStyles.listTime.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Asks for the local name of the contact. Returns the trimmed name ('' to
/// remove it) or null when cancelled.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial, required this.hint});

  final String initial;
  final String hint;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AlertDialog(
      // Scrolls in a short window (keyboard open in landscape, large font).
      scrollable: true,
      insetPadding: dialogInsetPadding(context),
      title: Text(l10n.rename),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            key: const Key('rename-field'),
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(64)],
            onSubmitted: (_) => _save(),
            style: inputTextStyle.copyWith(color: p.textPrimary),
            // The page gray, so the field stays visible on the dark dialog
            // (its default fill is the dialog color there).
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: inputTextStyle.copyWith(color: p.textSecondary),
              fillColor: p.groupedBackground,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.thisNameIsOnlySavedOn,
            style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        TextButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
