import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/dialog_insets.dart';
import '../../core/widgets/grouped_card.dart';
import '../../domain/chat_models.dart';
import '../../nostr/contact_link.dart';
import '../../l10n/l10n.dart';

/// Block system (19/11/2026): "Người dùng đã chặn", opened from Cài đặt >
/// Tuỳ chọn. Lists everyone the user blocked, from a chat, from the chat
/// list, or here by pasting a key, including people whose chat was deleted
/// since: the block lives in its own table (`BlockedUser`), not in the
/// chat. "Bỏ chặn" lifts a block (after a confirmation); "Chặn một khoá"
/// blocks a key that never wrote to the user.
///
/// What a block does (bitchat: `PrivateChatManager.blockPeer`): every
/// private message, file, friend request, key confirmation, group invite,
/// group message and direct-transfer signal of that key is dropped on
/// arrival, without a receipt, a notification or a chat. The composer of
/// their chat is replaced by "Bỏ chặn". Nothing is sent to them.
class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  Future<void> _unblock(BuildContext context, BlockedPerson person) async {
    final chats = AppScope.of(context).chats;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        insetPadding: dialogInsetPadding(dialogContext),
        title: Text(l10n.unblock(person.displayName)),
        content: Text(l10n.youWillGetMessagesFilesAnd2),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('blocked-unblock-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.unblock2),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await chats.setBlocked(person.pubkey, false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.unblocked(person.displayName))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.thatDidNotWorkPleaseTry)));
    }
  }

  Future<void> _blockKey(BuildContext context) async {
    final s = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final key = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _BlockKeyDialog(ownKey: s.identity.publicKeyHex),
    );
    if (key == null) return;
    try {
      await s.chats.setBlocked(key, true);
      messenger.showSnackBar(SnackBar(content: Text(l10n.keyBlocked)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.thatDidNotWorkPleaseTry)));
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
                child: StreamBuilder<List<BlockedPerson>>(
                  stream: s.chats.watchBlockedUsers(),
                  builder: (context, snapshot) {
                    final people = snapshot.data ?? const <BlockedPerson>[];
                    return ListView(
                      padding: const EdgeInsets.only(bottom: 28),
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(34, 10, 34, 0),
                          child: Text(l10n.hahaIgnoresEveryMessageFileFriend, style: note),
                        ),
                        const SizedBox(height: 16),
                        GroupedCard(
                          children: <Widget>[
                            InkWell(
                              key: const Key('blocked-add-key'),
                              onTap: () => _blockKey(context),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                child: Row(
                                  children: <Widget>[
                                    const Icon(LucideIcons.ban, size: 22, color: AppColors.danger),
                                    const SizedBox(width: 12),
                                    Text(
                                      l10n.blockAKey,
                                      style: AppTextStyles.rowTitle.copyWith(
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SectionHeader(l10n.blocked2(people.length)),
                        if (people.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(34, 4, 34, 0),
                            child: Text(l10n.nobodyBlocked, style: note),
                          )
                        else
                          GroupedCard(
                            dividerIndent: 76,
                            children: <Widget>[
                              for (final person in people)
                                _BlockedRow(
                                  person: person,
                                  onUnblock: () => _unblock(context, person),
                                ),
                            ],
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlockedRow extends StatelessWidget {
  const _BlockedRow({required this.person, required this.onUnblock});

  final BlockedPerson person;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: <Widget>[
          ContactAvatar(publicKeyHex: person.pubkey, name: person.displayName, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  person.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  _shortNpub(person.npub),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            key: ValueKey<String>('blocked-unblock-${person.pubkey}'),
            onPressed: onUnblock,
            child: Text(l10n.unblock2),
          ),
        ],
      ),
    );
  }
}

/// Asks for a key to block: npub, nprofile, hex, nostr: or a haha://contact
/// link (the same inputs as "Tin nhắn mới", via [ContactLink.parse]).
/// Pops with the 64-char hex key, or null when cancelled.
class _BlockKeyDialog extends StatefulWidget {
  const _BlockKeyDialog({required this.ownKey});

  final String ownKey;

  @override
  State<_BlockKeyDialog> createState() => _BlockKeyDialogState();
}

class _BlockKeyDialogState extends State<_BlockKeyDialog> {
  final TextEditingController _input = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    String? key;
    try {
      key = ContactLink.parse(_input.text.trim());
    } catch (_) {
      key = null;
    }
    if (key == null) {
      setState(() => _error = l10n.thisIsNotANostrPublic);
      return;
    }
    if (key == widget.ownKey) {
      setState(() => _error = l10n.thisIsYourOwnKey);
      return;
    }
    Navigator.of(context).pop(key);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: dialogInsetPadding(context),
      title: Text(l10n.blockAKey),
      content: TextField(
        key: const Key('blocked-key-field'),
        controller: _input,
        autofocus: true,
        maxLength: 2000,
        decoration: InputDecoration(hintText: 'npub1…', errorText: _error, counterText: ''),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        TextButton(
          key: const Key('blocked-key-confirm'),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: _submit,
          child: Text(l10n.block2),
        ),
      ],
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
                  l10n.blockedUsers,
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

/// First 10 characters, "…", last 8 (like the chat header; kept here so
/// this feature does not import the conversation feature).
String _shortNpub(String npub) {
  if (npub.length <= 19) return npub;
  return '${npub.substring(0, 10)}…${npub.substring(npub.length - 8)}';
}
