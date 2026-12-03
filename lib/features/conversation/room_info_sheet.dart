import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/room_avatar.dart';
import '../../domain/room_models.dart';
import '../../nostr/nip19.dart';
import 'widgets/conversation_parts.dart';
import '../../l10n/l10n.dart';

/// What the user picked in the group / channel info sheet. The room page
/// does it, so the sheet only closes.
enum RoomInfoAction { share, addMembers, favorite, leave }

/// Module 4: info sheet of a group (name, key, add members, members, leave)
/// or a channel (name, description, QR, unfollow / delete), opened from the
/// header of the room page.
Future<RoomInfoAction?> showRoomInfoSheet(BuildContext context, {required String roomId}) {
  return showRoundedSheet<RoomInfoAction>(
    context,
    (_) => RoomInfoSheet(roomId: roomId),
    color: AppPalette.of(context).sheet,
  );
}

class RoomInfoSheet extends StatefulWidget {
  const RoomInfoSheet({super.key, required this.roomId});

  final String roomId;

  @override
  State<RoomInfoSheet> createState() => _RoomInfoSheetState();
}

class _RoomInfoSheetState extends State<RoomInfoSheet> {
  StreamSubscription<RoomDetails?>? _sub;
  RoomDetails? _room;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sub ??= AppScope.of(context).rooms.watchRoom(widget.roomId).listen((room) {
      if (mounted) setState(() => _room = room);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _pick(RoomInfoAction action) => Navigator.of(context).pop(action);

  bool _busy = false;

  /// Runs an owner action, then tells the user how it went.
  Future<void> _run(Future<void> Function() action, String done) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _busy = true);
    var ok = true;
    try {
      await action();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    messenger?.showSnackBar(SnackBar(content: Text(ok ? done : l10n.roomActionFailed)));
  }

  Future<void> _rotateKey(RoomDetails room) async {
    final ok = await confirmContactAction(
      context,
      title: l10n.roomRotateKeyQuestion,
      message: l10n.roomRotateKeyMessage,
      confirmLabel: l10n.roomRotateKey,
      destructive: false,
    );
    if (!ok || !mounted) return;
    final rooms = AppScope.of(context).rooms;
    await _run(() => rooms.rotateGroupKey(room.roomId), l10n.roomKeyChanged);
  }

  /// 28/11/2026: owner: deletes the group for everyone (messages stay).
  Future<void> _dissolve(RoomDetails room) async {
    final ok = await confirmContactAction(
      context,
      title: l10n.deleteGroupQuestion,
      message: l10n.deleteGroupMessage,
      confirmLabel: l10n.deleteGroupForEveryone,
    );
    if (!ok || !mounted) return;
    final rooms = AppScope.of(context).rooms;
    await _run(() => rooms.dissolveGroup(room.roomId), l10n.groupDeleted);
  }

  Future<void> _removeMember(RoomDetails room, RoomMember member) async {
    final ok = await confirmContactAction(
      context,
      title: l10n.roomRemoveMemberQuestion(member.displayName),
      message: l10n.roomRemoveMemberMessage(member.displayName),
      confirmLabel: l10n.roomRemoveMember,
    );
    if (!ok || !mounted) return;
    final rooms = AppScope.of(context).rooms;
    await _run(
      () => rooms.removeMember(room.roomId, member.pubkey),
      l10n.roomMemberRemoved(member.displayName),
    );
  }

  Future<void> _answer(RoomDetails room, RoomMember request, {required bool approve}) async {
    final rooms = AppScope.of(context).rooms;
    await _run(
      () => approve
          ? rooms.approveJoin(room.roomId, request.pubkey)
          : rooms.declineJoin(room.roomId, request.pubkey),
      approve
          ? l10n.roomRequestApproved(request.displayName)
          : l10n.roomRequestDeclined(request.displayName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    final room = _room;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: room == null
            ? const Padding(padding: EdgeInsets.fromLTRB(16, 10, 16, 160), child: SheetHandle())
            : SingleChildScrollView(
                padding: const EdgeInsets.only(top: 10, bottom: 16),
                child: _content(context, room),
              ),
      ),
    );
  }

  Widget _content(BuildContext context, RoomDetails room) {
    final p = AppPalette.of(context);
    final isGroup = room.isGroup;
    final String subtitle;
    if (isGroup) {
      subtitle = switch (room.joinState) {
        RoomJoinState.member => l10n.privateGroupMembers(room.members.length),
        RoomJoinState.pending => l10n.roomPendingSubtitle,
        RoomJoinState.declined => l10n.roomDeclinedSubtitle,
        RoomJoinState.removed => l10n.roomRemovedSubtitle,
        RoomJoinState.dissolved => l10n.roomDissolvedSubtitle,
      };
    } else {
      subtitle = room.isOwner ? l10n.publicChannelYouAreTheOwner : l10n.publicChannel;
    }
    final String leaveLabel;
    if (isGroup) {
      leaveLabel = room.joinState == RoomJoinState.member || room.joinState == RoomJoinState.pending
          ? l10n.leaveGroup2
          : l10n.deleteGroupFromPhone;
    } else {
      leaveLabel = room.isOwner ? l10n.deleteChannelFromPhone : l10n.unfollowChannel2;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SheetHandle(),
        const SizedBox(height: 16),
        Center(child: RoomAvatar(isChannel: !isGroup, size: 84)),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            room.name,
            textAlign: TextAlign.center,
            style: AppTextStyles.profileName.copyWith(
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
        ),
        if (room.about != null && room.about!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 0),
            child: Text(
              room.about!,
              textAlign: TextAlign.center,
              style: AppTextStyles.explanation.copyWith(color: p.textPrimary),
            ),
          ),
        const SizedBox(height: 18),
        if (isGroup && room.joinState != RoomJoinState.member)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Text(
              switch (room.joinState) {
                RoomJoinState.pending => l10n.roomPendingBanner,
                RoomJoinState.declined => l10n.roomDeclinedBanner,
                RoomJoinState.dissolved => l10n.roomDissolvedBanner,
                _ => l10n.roomRemovedBanner,
              },
              key: const Key('room-info-state'),
              textAlign: TextAlign.center,
              style: AppTextStyles.explanation.copyWith(color: p.textSecondary),
            ),
          ),
        if (room.canManage && room.joinRequests.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.roomJoinRequests(room.joinRequests.length)),
          GroupedCard(
            dividerIndent: 70,
            children: <Widget>[
              for (final q in room.joinRequests)
                _RequestRow(
                  key: Key('room-request-${q.pubkey}'),
                  request: q,
                  busy: _busy,
                  onApprove: () => _answer(room, q, approve: true),
                  onDecline: () => _answer(room, q, approve: false),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (room.isActiveMember)
          GroupedCard(
            children: <Widget>[
              GroupedRow(
                key: const Key('room-info-share'),
                icon: isGroup ? LucideIcons.keyRound : LucideIcons.qrCode,
                title: isGroup ? l10n.groupKey : l10n.channelQrCode,
                subtitle: isGroup ? l10n.qrCodeAndKeyToInvite : l10n.soOthersCanFollowTheChannel,
                onTap: () => _pick(RoomInfoAction.share),
              ),
              if (room.canAddMembers)
                GroupedRow(
                  key: const Key('room-info-add'),
                  icon: LucideIcons.userPlus,
                  title: l10n.addMembers,
                  onTap: () => _pick(RoomInfoAction.addMembers),
                ),
              if (room.canManage)
                GroupedRow(
                  key: const Key('room-info-rotate'),
                  icon: LucideIcons.refreshCw,
                  title: l10n.roomRotateKey,
                  subtitle: l10n.roomRotateKeySubtitle(room.keyEpoch + 1),
                  onTap: _busy ? null : () => _rotateKey(room),
                ),
              GroupedRow(
                key: const Key('room-info-favorite'),
                icon: LucideIcons.star,
                title: room.isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
                onTap: () => _pick(RoomInfoAction.favorite),
              ),
            ],
          ),
        if (isGroup && room.members.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.members(room.members.length)),
          GroupedCard(
            dividerIndent: 70,
            children: <Widget>[
              for (final m in room.members)
                _MemberRow(
                  member: m,
                  onRemove: room.canManage && !m.isMe && !_busy
                      ? () => _removeMember(room, m)
                      : null,
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        GroupedCard(
          children: <Widget>[
            if (room.canManage)
              GroupedRow(
                key: const Key('room-info-dissolve'),
                icon: LucideIcons.trash2,
                iconColor: AppColors.danger,
                titleColor: AppColors.danger,
                title: l10n.deleteGroupForEveryone,
                subtitle: l10n.deleteGroupForEveryoneSubtitle,
                onTap: _busy ? null : () => _dissolve(room),
              ),
            GroupedRow(
              key: const Key('room-info-leave'),
              icon: isGroup ? LucideIcons.logOut : LucideIcons.trash2,
              iconColor: AppColors.danger,
              titleColor: AppColors.danger,
              title: leaveLabel,
              onTap: () => _pick(RoomInfoAction.leave),
            ),
          ],
        ),
      ],
    );
  }
}

/// Owner: someone who joined with the key, with "Duyệt" and "Từ chối".
class _RequestRow extends StatelessWidget {
  const _RequestRow({
    super.key,
    required this.request,
    required this.busy,
    required this.onApprove,
    required this.onDecline,
  });

  final RoomMember request;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
      child: Row(
        children: <Widget>[
          ContactAvatar(publicKeyHex: request.pubkey, name: request.displayName, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  request.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                ),
                Text(
                  Nip19.shortNpub(Nip19.encodeNpub(request.pubkey)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('room-request-decline'),
            onPressed: busy ? null : onDecline,
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(l10n.roomDecline),
          ),
          FilledButton(
            key: const Key('room-request-approve'),
            onPressed: busy ? null : onApprove,
            child: Text(l10n.roomApprove),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, this.onRemove});

  final RoomMember member;

  /// Owner: "Xoá khỏi nhóm" for this member.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final role = <String>[if (member.isMe) l10n.you, if (member.isOwner) l10n.groupCreator];
    final subtitle = role.isEmpty
        ? Nip19.shortNpub(Nip19.encodeNpub(member.pubkey))
        : role.join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 16, 8),
      child: Row(
        children: <Widget>[
          ContactAvatar(publicKeyHex: member.pubkey, name: member.displayName, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  member.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              key: Key('room-member-remove-${member.pubkey}'),
              tooltip: l10n.roomRemoveMember,
              icon: const Icon(LucideIcons.userMinus, color: AppColors.danger, size: 20),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}
