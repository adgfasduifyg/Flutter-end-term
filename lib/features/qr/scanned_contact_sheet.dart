import 'package:flutter/material.dart';

import '../../app/app_actions.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/display_name.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../domain/chat_models.dart';
import '../../nostr/nip19.dart';
import 'qr_format.dart';
import '../../l10n/l10n.dart';

/// Module 3 + 6: the popup shown after scanning a person's QR code (or
/// opening their haha:// link): avatar, name, short key, the question "Kết
/// bạn với X?" and the button "Kết bạn". It is the confirmation asked before
/// adding a friend (user request of 26/11/2026).
///
/// "Kết bạn" ([AppActions.addFriendFromQr]): creates the chat if needed,
/// marks the key verified and sends "... đã xác nhận khoá của bạn" (once),
/// then sends a friend request (kind 1816). When the other person had
/// already asked, it accepts at once and both are friends. The other person
/// still accepts a request themselves: a QR image can be passed around, and
/// friends may send each other files.
///
/// Already friends, a request already sent, or a blocked person: the button
/// only opens the chat (an unverified key is still confirmed). Returns true
/// when done (the caller opens the chat), false when cancelled.
Future<bool> showScannedContactSheet(BuildContext context, String peer) async {
  final s = AppScope.of(context);
  ContactDetails? contact;
  try {
    contact = await s.chats.watchContact(peer).first;
  } catch (_) {
    contact = null;
  }
  if (!context.mounted) return false;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final p = AppPalette.of(context);
  final result = await showModalBottomSheet<bool>(
    context: context,
    // Cùng màu với các bảng khác của app (trắng; xám tối trên nền đen).
    backgroundColor: dark ? p.sheet : p.card,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radius)),
    ),
    builder: (context) => DefaultTextStyle(
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 14,
        color: AppPalette.of(context).textPrimary,
      ),
      child: _ScannedContactSheet(peer: peer, contact: contact),
    ),
  );
  return result ?? false;
}

class _ScannedContactSheet extends StatefulWidget {
  const _ScannedContactSheet({required this.peer, required this.contact});

  final String peer;

  /// Null: người này chưa có trong danh sách chat.
  final ContactDetails? contact;

  @override
  State<_ScannedContactSheet> createState() => _ScannedContactSheetState();
}

class _ScannedContactSheetState extends State<_ScannedContactSheet> {
  bool _busy = false;
  String? _error;

  ContactDetails? get _contact => widget.contact;

  String get _name => _contact?.displayName ?? anonNameFor(widget.peer);

  bool get _blocked => _contact?.isBlocked ?? false;

  FriendState get _friendState => _contact?.friendState ?? FriendState.none;

  /// A friend request (or the accept of theirs) goes out.
  bool get _willBefriend =>
      !_blocked &&
      (_friendState == FriendState.none || _friendState == FriendState.requestReceived);

  /// Something is sent at all (the key confirmation alone counts).
  bool get _willAct => !_blocked && (_willBefriend || !(_contact?.isVerified ?? false));

  String get _buttonLabel {
    if (!_willBefriend) return l10n.openChat;
    return _friendState == FriendState.requestReceived ? l10n.qrAcceptFriend : l10n.qrAddFriend;
  }

  String get _explanation {
    final name = _name;
    if (_blocked) return l10n.youAreBlockingUnblockThemIn(name);
    return switch (_friendState) {
      FriendState.friends => l10n.qrAlreadyFriends(name),
      FriendState.requestSent => l10n.qrRequestPending(name),
      FriendState.requestReceived => l10n.qrAcceptFriendQuestion(name),
      FriendState.none => l10n.qrAddFriendQuestion(name, name),
    };
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final navigator = Navigator.of(context);
    if (!_willAct) {
      navigator.pop(true);
      return;
    }
    final s = AppScope.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppActions.addFriendFromQr(s, widget.peer);
      if (mounted) navigator.pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.qrAddFriendFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final npub = _npubOf(widget.peer);
    return PopScope(
      // Đang lưu: chờ xong rồi mới đóng, để không mở đoạn chat nửa chừng.
      canPop: !_busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppDimens.pagePadding, 8, AppDimens.pagePadding, 16),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _Handle(),
              const SizedBox(height: 22),
              Center(
                child: ContactAvatar(publicKeyHex: widget.peer, name: _name, size: 72),
              ),
              const SizedBox(height: 12),
              Text(
                _name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.profileName.copyWith(color: p.textPrimary),
              ),
              const SizedBox(height: 4),
              Semantics(
                label: l10n.publicKey2(npub),
                excludeSemantics: true,
                child: Text(
                  shortQrNpub(npub),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(color: p.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  _error ?? _explanation,
                  key: const Key('scanned-contact-text'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.explanation.copyWith(
                    color: _error != null ? AppColors.danger : p.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(label: _buttonLabel, loading: _busy, onPressed: _confirm),
              const SizedBox(height: 6),
              SizedBox(
                height: 44,
                child: TextButton(
                  onPressed: _busy ? null : () => Navigator.of(context).pop(false),
                  child: Text(
                    l10n.cancel,
                    style: AppTextStyles.link.copyWith(
                      color: _busy ? p.textSecondary : AppPalette.of(context).accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _npubOf(String hex) {
    try {
      return Nip19.encodeNpub(hex);
    } catch (_) {
      return hex;
    }
  }
}

/// Thanh xám nhỏ ở đầu bảng (như các bảng khác của app).
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: dark ? AppPalette.of(context).handle : const Color(0xFFC7C7CC),
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }
}
