import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/room_avatar.dart';
import '../../domain/room_models.dart';
import 'widgets/room_form_parts.dart';
import '../../l10n/l10n.dart';

enum JoinRoomKind { group, channel }

/// Frame 13 "Tham gia nhóm" (group key) and frame 27 "Theo dõi kênh"
/// (channel code): the code is checked as it is typed, then the group or
/// channel is looked up on the relays and shown under "XEM TRƯỚC".
class JoinRoomPage extends StatefulWidget {
  const JoinRoomPage({super.key, required this.kind, this.initialCode});

  final JoinRoomKind kind;

  /// A key or link received from the QR scanner or a haha:// link.
  final String? initialCode;

  @override
  State<JoinRoomPage> createState() => _JoinRoomPageState();
}

class _JoinRoomPageState extends State<JoinRoomPage> {
  static const int _maxLength = 1000;

  late final TextEditingController _code = TextEditingController(text: widget.initialCode ?? '');

  /// Group secret or channel key of the current text (null when invalid).
  String? _parsed;
  RoomPreview? _preview;
  bool _loading = false;
  bool _busy = false;
  int _lookup = 0;

  bool get _isGroup => widget.kind == JoinRoomKind.group;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lookup == 0 && _code.text.isNotEmpty) {
      _lookup = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _onChanged(_code.text));
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  String? _parse(String input) {
    final rooms = AppScope.of(context).rooms;
    try {
      return _isGroup ? rooms.parseGroupKey(input) : rooms.parseChannelCode(input);
    } catch (_) {
      return null;
    }
  }

  Future<void> _onChanged(String text) async {
    final parsed = _parse(text);
    if (parsed == _parsed && (_preview != null || _loading)) return;
    final lookup = ++_lookup;
    setState(() {
      _parsed = parsed;
      _preview = null;
      _loading = parsed != null;
    });
    if (parsed == null) return;
    final rooms = AppScope.of(context).rooms;
    RoomPreview? preview;
    try {
      preview = _isGroup ? await rooms.previewGroup(parsed) : await rooms.previewChannel(parsed);
    } catch (_) {
      preview = null;
    }
    if (!mounted || lookup != _lookup) return;
    setState(() {
      _loading = false;
      _preview = preview;
    });
  }

  Future<void> _scan() async {
    // Untyped: the app's routes are MaterialPageRoute<void>, a typed push
    // would fail its cast. The scanner pops with the text read (a String).
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.qr,
      arguments: const QrPageArgs(tab: QrPageArgs.scanTab, returnResult: true),
    );
    final raw = result is String ? result : null;
    if (!mounted || raw == null || raw.trim().isEmpty) return;
    final text = raw.trim();
    // A channel link scanned on "Tham gia nhóm" (or the reverse): open the
    // right screen instead of showing "không hợp lệ".
    final rooms = AppScope.of(context).rooms;
    final other = _isGroup ? rooms.parseChannelCode(text) : rooms.parseGroupKey(text);
    final isLink = text.toLowerCase().startsWith('haha://');
    if (isLink && _parse(text) == null && other != null) {
      Navigator.of(context).pushReplacementNamed(
        _isGroup ? AppRoutes.followChannel : AppRoutes.joinGroup,
        arguments: text,
      );
      return;
    }
    _code.value = TextEditingValue(
      text: text.length > _maxLength ? text.substring(0, _maxLength) : text,
    );
    await _onChanged(_code.text);
  }

  Future<void> _join() async {
    final parsed = _parsed;
    final preview = _preview;
    if (_busy || parsed == null || preview == null) return;
    final s = AppScope.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final id = preview.alreadyJoined
          ? preview.roomId
          : (_isGroup
                ? await s.rooms.joinGroup(parsed, preview)
                : await s.rooms.followChannel(preview));
      if (!mounted || !(route?.isCurrent ?? true)) return;
      // 26/11/2026: a group with an owner waits for the owner's approval.
      if (_isGroup && !preview.alreadyJoined && preview.ownerPubkey != null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.joinRequestSent)));
      }
      navigator.pushReplacementNamed(AppRoutes.room, arguments: id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            roomErrorText(
              e,
              fallback: _isGroup
                  ? l10n.couldNotJoinTheGroupPlease
                  : l10n.couldNotFollowTheChannelPlease,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final String label;
    if (preview?.alreadyJoined ?? false) {
      label = _isGroup ? l10n.openGroup : l10n.openChannel;
    } else {
      label = _isGroup ? 'Tham gia' : l10n.follow;
    }
    final invalid = _code.text.trim().isNotEmpty && _parsed == null;
    return RoomFormScaffold(
      title: _isGroup ? l10n.joinGroup : l10n.followAChannel,
      button: PrimaryButton(
        key: const Key('join-room-button'),
        label: label,
        loading: _busy,
        onPressed: preview == null ? null : _join,
      ),
      children: <Widget>[
        RoomSectionTitle(_isGroup ? l10n.groupKey : l10n.channelCode, top: 26),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _code,
          builder: (context, value, _) => RoomTextField(
            fieldKey: const Key('join-room-code'),
            controller: _code,
            hintText: _isGroup ? 'HAHA-…' : 'npub1…',
            maxLength: _maxLength,
            maxLines: 3,
            monospace: true,
            hasError: invalid,
            onChanged: _onChanged,
            trailing: value.text.isEmpty
                ? null
                : FieldIconButton(
                    icon: LucideIcons.x,
                    tooltip: l10n.delete,
                    onPressed: () {
                      _code.clear();
                      _onChanged('');
                    },
                  ),
          ),
        ),
        RoomHint(
          text: invalid
              ? (_isGroup ? l10n.invalidGroupKeyCheckTheKey : l10n.invalidChannelCodeCheckTheCode)
              : (_isGroup ? l10n.enterTheGroupKeyYouWere : l10n.pasteTheChannelCodeYouWere),
          isError: invalid,
          bottom: 0,
        ),
        _ScanButton(onPressed: _busy ? null : _scan),
        if (_parsed != null) ...<Widget>[
          RoomSectionTitle(l10n.preview),
          _PreviewCard(isGroup: _isGroup, loading: _loading, preview: preview),
        ],
      ],
    );
  }
}

/// "Quét mã QR": opens the QR module's scanner, which returns the text read.
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.pagePadding, 12, AppDimens.pagePadding, 0),
      child: SecondaryButton(
        key: const Key('join-room-scan'),
        label: l10n.scanQrCode,
        icon: LucideIcons.scanLine,
        onPressed: onPressed,
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.isGroup, required this.loading, required this.preview});

  final bool isGroup;
  final bool loading;
  final RoomPreview? preview;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final preview = this.preview;
    Widget content;
    if (loading) {
      content = Column(
        children: <Widget>[
          const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.4)),
          const SizedBox(height: 14),
          Text(
            isGroup ? l10n.lookingForTheGroupOnThe : l10n.lookingForTheChannelOnThe,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: p.textSecondary),
          ),
        ],
      );
    } else if (preview == null) {
      content = Text(
        l10n.cannotCheckRightNowCheckYour,
        textAlign: TextAlign.center,
        style: AppTextStyles.caption.copyWith(color: p.textSecondary),
      );
    } else {
      final String subtitle;
      if (isGroup) {
        final count = preview.memberCount;
        subtitle = count == null || count == 0 ? l10n.group : l10n.groupMembers2(count);
      } else {
        subtitle = l10n.publicChannel;
      }
      content = Column(
        children: <Widget>[
          RoomAvatar(isChannel: !isGroup, size: 72),
          const SizedBox(height: 14),
          Text(
            preview.name,
            textAlign: TextAlign.center,
            style: AppTextStyles.largeTitle.copyWith(color: p.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.caption.copyWith(color: p.textSecondary)),
          if (preview.about != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              preview.about!,
              textAlign: TextAlign.center,
              style: AppTextStyles.explanation.copyWith(color: p.textPrimary),
            ),
          ],
          if (!preview.found) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              isGroup ? l10n.theKeyIsValidButNo : l10n.theCodeIsValidButNo,
              textAlign: TextAlign.center,
              style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
            ),
          ],
          if (preview.alreadyJoined) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              isGroup ? l10n.youAreAlreadyInThisGroup : l10n.youAlreadyHaveThisChannel,
              style: AppTextStyles.rowSubtitle.copyWith(color: AppColors.success),
            ),
          ],
          const SizedBox(height: 14),
          _InfoPill(
            icon: isGroup ? LucideIcons.lock : LucideIcons.megaphone,
            text: isGroup ? l10n.groupMessagesAreEncryptedWithThe : l10n.onlyTheChannelOwnerCanPost,
          ),
        ],
      );
    }
    return RoomCard(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
      child: SizedBox(width: double.infinity, child: content),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: p.iconCircle,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: AppPalette.of(context).accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(text, style: AppTextStyles.rowSubtitle.copyWith(color: AppPalette.of(context).accent)),
          ),
        ],
      ),
    );
  }
}
