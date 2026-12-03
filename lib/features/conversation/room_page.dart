import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/room_avatar.dart';
import '../../core/widgets/room_removal.dart';
import '../../domain/message_status.dart';
import '../../domain/room_models.dart';
import 'room_info_sheet.dart';
import 'widgets/composer.dart';
import 'widgets/conversation_parts.dart';
import 'widgets/message_actions.dart';
import '../../l10n/l10n.dart';

/// Module 4: frame 14 "Chat nhóm", frame 26 "Kênh – Chủ kênh" and frame 28
/// "Kênh – Người theo dõi".
///
/// Group: every member writes; incoming bubbles show the sender. Channel:
/// only the owner posts (the composer says "Đăng bài lên kênh..."); a
/// follower gets "Bỏ theo dõi kênh" instead of the composer.
class RoomPage extends StatefulWidget {
  const RoomPage({super.key, required this.roomId});

  final String roomId;

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> with WidgetsBindingObserver {
  /// Same as the private chat: no header in a very short window.
  static const double _minHeightForHeader = 260;

  // Only the room page that set `openRoom` last may clear it.
  static int _nextId = 0;
  static int? _openOwner;
  final int _id = _nextId++;

  final TextEditingController _input = TextEditingController();

  /// 26/11/2026: the group message being answered.
  RoomMessage? _replyTo;
  final ScrollController _scroll = ScrollController();
  AppServices? _s;
  StreamSubscription<RoomDetails?>? _roomSub;
  StreamSubscription<List<RoomMessage>>? _messagesSub;
  RoomDetails? _room;
  bool _roomLoaded = false;
  List<RoomMessage>? _messages;
  int _incomingCount = -1;
  bool _foreground = true;

  /// Leaving or unfollowing: the room disappears on purpose.
  bool _leaving = false;

  String get _roomId => widget.roomId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s != null) return;
    final s = AppScope.of(context);
    _s = s;
    _roomSub = s.rooms.watchRoom(_roomId).listen((room) {
      if (!mounted) return;
      setState(() {
        _room = room;
        _roomLoaded = true;
      });
    }, onError: (Object _) {});
    _messagesSub = s.rooms
        .watchMessages(_roomId)
        .listen(
          _onMessages,
          onError: (Object _) {
            if (mounted) setState(() => _messages ??= const <RoomMessage>[]);
          },
        );
    _markOpen();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_foreground) {
        _foreground = true;
        _markOpen();
      }
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_foreground) {
        _foreground = false;
        _clearOpen();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _roomSub?.cancel();
    _messagesSub?.cancel();
    _clearOpen();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _markOpen() {
    final s = _s;
    if (s == null) return;
    _openOwner = _id;
    s.rooms.openRoom = _roomId;
    _markRead();
  }

  void _clearOpen() {
    if (_openOwner != _id) return;
    _openOwner = null;
    _s?.rooms.openRoom = null;
  }

  void _markRead() => _s?.rooms.markRead(_roomId).catchError((Object _) {});

  void _onMessages(List<RoomMessage> messages) {
    if (!mounted) return;
    final incoming = messages.where((m) => !m.fromMe).length;
    if (_incomingCount >= 0 && incoming > _incomingCount && _foreground) _markRead();
    _incomingCount = incoming;
    setState(() => _messages = messages);
  }

  void _scrollToBottom() {
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }

  void _showError(Object error, String fallback) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(serviceErrorText(error, fallback: fallback))));
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final replyTo = _replyTo?.messageId;
    _input.clear();
    setState(() => _replyTo = null);
    _scrollToBottom();
    try {
      await _s!.rooms.sendText(_roomId, text, replyTo: replyTo);
    } catch (e) {
      if (!mounted) return;
      if (_input.text.isEmpty) {
        _input.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
      _showError(e, l10n.couldNotSendPleaseTryAgain);
    }
  }

  Future<void> _retry(RoomMessage message) async {
    try {
      await _s!.rooms.retry(message.messageId);
    } catch (e) {
      _showError(e, l10n.couldNotResendPleaseTryAgain);
    }
  }

  Future<void> _copy(RoomMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: message.text));
    messenger.showSnackBar(SnackBar(content: Text(l10n.messageCopied)));
  }

  Future<void> _showMessageActions(RoomMessage message) async {
    final failed = message.fromMe && message.status == MessageStatus.failed;
    // 26/11/2026: answer and react in groups (members only).
    final room = _room;
    final canAnswer = room != null && room.isGroup && room.isActiveMember && !message.isSystem;
    String? picked;
    final action = await showRoundedSheet<_MessageAction>(
      context,
      (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SheetHandle(),
              const SizedBox(height: 8),
              if (canAnswer)
                ReactionPicker(
                  current: myReaction(message.reactions),
                  onPick: (emoji) {
                    picked = emoji;
                    Navigator.of(sheetContext).pop(_MessageAction.react);
                  },
                ),
              if (canAnswer)
                SheetActionRow(
                  icon: LucideIcons.reply,
                  label: l10n.actionReply,
                  onTap: () => Navigator.of(sheetContext).pop(_MessageAction.reply),
                ),
              if (failed)
                SheetActionRow(
                  icon: LucideIcons.rotateCw,
                  label: l10n.resend,
                  onTap: () => Navigator.of(sheetContext).pop(_MessageAction.retry),
                ),
              SheetActionRow(
                icon: LucideIcons.copy,
                label: l10n.copy,
                onTap: () => Navigator.of(sheetContext).pop(_MessageAction.copy),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MessageAction.retry:
        await _retry(message);
      case _MessageAction.copy:
        await _copy(message);
      case _MessageAction.reply:
        setState(() => _replyTo = message);
      case _MessageAction.react:
        final emoji = picked;
        if (emoji != null) await _react(message, emoji);
    }
  }

  /// 26/11/2026: [emoji] on a group message; the same emoji again takes it
  /// back.
  Future<void> _react(RoomMessage message, String emoji) async {
    final send = myReaction(message.reactions) == emoji ? '' : emoji;
    try {
      await _s!.rooms.sendReaction(_roomId, message.messageId, send);
    } catch (e) {
      if (mounted) _showError(e, l10n.thatDidNotWorkPleaseTry);
    }
  }

  // ---------------------------------------------------------------------------
  // Header actions
  // ---------------------------------------------------------------------------

  void _openShare(RoomDetails room) {
    Navigator.of(context).pushNamed(
      room.isGroup ? AppRoutes.groupKey : AppRoutes.channelQr,
      arguments: RoomShareArgs(room.roomId, fromRoom: true),
    );
  }

  void _openAddMembers(RoomDetails room) {
    Navigator.of(context).pushNamed(
      AppRoutes.addMembers,
      arguments: AddMembersArgs(roomId: room.roomId, groupName: room.name),
    );
  }

  Future<void> _toggleFavorite(RoomDetails room) async {
    try {
      await _s!.rooms.setFavorite(room.roomId, !room.isFavorite);
    } catch (e) {
      _showError(e, l10n.thatDidNotWorkPleaseTry);
    }
  }

  Future<void> _showInfo() async {
    final room = _room;
    if (room == null) return;
    final action = await showRoomInfoSheet(context, roomId: room.roomId);
    if (!mounted || action == null) return;
    final current = _room;
    if (current == null) return;
    switch (action) {
      case RoomInfoAction.share:
        _openShare(current);
      case RoomInfoAction.addMembers:
        _openAddMembers(current);
      case RoomInfoAction.favorite:
        await _toggleFavorite(current);
      case RoomInfoAction.leave:
        await _leave(current);
    }
  }

  /// "Rời nhóm", "Bỏ theo dõi kênh" or (owner) "Xoá kênh", after asking.
  Future<void> _leave(RoomDetails room) async {
    final ok = await confirmRoomRemoval(context, room);
    if (!ok || !mounted) return;
    final navigator = Navigator.of(context);
    setState(() => _leaving = true);
    try {
      if (room.isGroup) {
        await _s!.rooms.leaveGroup(room.roomId);
      } else {
        await _s!.rooms.removeChannel(room.roomId);
      }
      if (mounted) navigator.popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _leaving = false);
      _showError(e, room.isGroup ? l10n.couldNotLeaveTheGroupPlease : l10n.thatDidNotWorkPleaseTry);
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.background,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
    final room = _room;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: DecoratedBox(
        // Module 10: a gradient theme tints the chat background.
        decoration: BoxDecoration(color: p.chatBackground, gradient: p.chatGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: DefaultTextStyle(
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 14,
              color: p.textPrimary,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxHeight;
                final roomy = height >= _minHeightForHeader;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (roomy)
                      _Header(
                        room: room,
                        onInfo: _showInfo,
                        onShare: room == null || !room.isActiveMember
                            ? null
                            : () => _openShare(room),
                      )
                    else
                      SizedBox(height: MediaQuery.paddingOf(context).top),
                    if (room != null && room.canManage && room.joinRequests.isNotEmpty)
                      _RequestsBanner(count: room.joinRequests.length, onTap: _showInfo),
                    Expanded(
                      child: room == null && _roomLoaded && !_leaving
                          ? const _GoneNotice()
                          : _buildMessages(room),
                    ),
                    if (room != null) _bottomBar(room, height),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(RoomDetails room, double height) {
    if (room.isGroup && room.joinState != RoomJoinState.member) {
      // Waiting for the owner, refused or removed: nothing can be sent.
      return _GroupStateBar(
        text: switch (room.joinState) {
          RoomJoinState.pending => l10n.roomPendingBanner,
          RoomJoinState.declined => l10n.roomDeclinedBanner,
          RoomJoinState.dissolved => l10n.roomDissolvedBanner,
          _ => l10n.roomRemovedBanner,
        },
        actionLabel: room.joinState == RoomJoinState.pending
            ? l10n.leaveGroup2
            : l10n.deleteGroupFromPhone,
        onPressed: _leaving ? null : () => _leave(room),
      );
    }
    if (room.isGroup || room.isOwner) {
      final composer = Composer(
        controller: _input,
        onSend: _send,
        maxLines: _composerLines(context, height),
        hintText: room.isGroup ? l10n.message : l10n.postToTheChannel,
      );
      final reply = _replyTo;
      if (reply == null) return composer;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ReplyBar(
            name: reply.senderName,
            text: reply.text,
            onCancel: () => setState(() => _replyTo = null),
          ),
          composer,
        ],
      );
    }
    return _UnfollowBar(onPressed: _leaving ? null : () => _leave(room));
  }

  static int _composerLines(BuildContext context, double height) {
    final line =
        MediaQuery.textScalerOf(context).scale(inputTextStyle.fontSize!) * inputTextStyle.height!;
    final lines = ((height / 2 - Composer.chromeHeight) / line).floor();
    return lines.clamp(1, Composer.defaultMaxLines);
  }

  Widget _buildMessages(RoomDetails? room) {
    final messages = _messages;
    if (messages == null) return const SizedBox.shrink();
    final items = _buildItems(messages, room);
    final indexOf = <Key, int>{
      for (var i = 0; i < items.length; i++) items[i].key!: items.length - 1 - i,
    };
    final side = MediaQuery.paddingOf(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ListView.separated(
        controller: _scroll,
        reverse: true,
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(10 + side.left, 20, 10 + side.right, 14),
        itemCount: items.length,
        separatorBuilder: (context, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) => items[items.length - 1 - i],
        findItemIndexCallback: (key) => indexOf[key],
      ),
    );
  }

  /// Oldest first: day headers, system lines and bubbles. In a group, the
  /// sender's name is on the first bubble of a run and the avatar on the last.
  List<Widget> _buildItems(List<RoomMessage> messages, RoomDetails? room) {
    final now = DateTime.now();
    final isChannel = room != null && !room.isGroup;
    final items = <Widget>[];
    DateTime? lastDay;
    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      final local = m.createdAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (lastDay == null || day != lastDay) {
        lastDay = day;
        items.add(
          ChatPill(
            key: ValueKey<String>('day-${day.toIso8601String()}'),
            text: TimeFormat.dayHeader(m.createdAt, now: now),
          ),
        );
      }
      if (m.isSystem) {
        items.add(
          ChatPill(
            key: ValueKey<String>('msg-${m.messageId}'),
            icon: isChannel ? LucideIcons600.megaphone : LucideIcons600.hash,
            text: m.text,
          ),
        );
        continue;
      }
      final prev = i > 0 ? messages[i - 1] : null;
      final next = i + 1 < messages.length ? messages[i + 1] : null;
      bool sameRun(RoomMessage? o) =>
          o != null &&
          !o.isSystem &&
          o.senderPubkey == m.senderPubkey &&
          _sameDay(o.createdAt, m.createdAt);
      final failed = m.fromMe && m.status == MessageStatus.failed;
      items.add(
        RoomBubble(
          key: ValueKey<String>('msg-${m.messageId}'),
          message: m,
          isChannel: isChannel,
          showName: isChannel || !sameRun(prev),
          showAvatar: !sameRun(next),
          onTap: failed ? () => _showMessageActions(m) : () {},
          onLongPress: () => _showMessageActions(m),
          onReact: isChannel ? null : (emoji) => _react(m, emoji),
        ),
      );
    }
    return items;
  }

  static bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }
}

enum _MessageAction { retry, copy, reply, react }

/// Asks before leaving a group, unfollowing a channel or deleting an own
/// channel from the phone. True when confirmed.
Future<bool> confirmRoomRemoval(BuildContext context, RoomDetails room) {
  final texts = roomRemovalTexts(isGroup: room.isGroup, isOwner: room.isOwner, name: room.name);
  return confirmContactAction(
    context,
    title: texts.title,
    message: texts.message,
    confirmLabel: texts.confirmLabel,
  );
}

/// One group message or channel post.
class RoomBubble extends StatelessWidget {
  const RoomBubble({
    super.key,
    required this.message,
    required this.isChannel,
    required this.showName,
    required this.showAvatar,
    required this.onTap,
    required this.onLongPress,
    this.onReact,
  });

  static const double _avatarSize = 30;

  final RoomMessage message;
  final bool isChannel;

  /// Sender name at the top of the bubble (group: first of a run; channel:
  /// always, as in frame 26).
  final bool showName;

  /// Group, incoming: the sender's avatar next to the last bubble of a run.
  final bool showAvatar;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// 26/11/2026: a reaction chip was tapped.
  final void Function(String emoji)? onReact;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // Channel posts sit on the left even for the owner, like Figma 26.
    final right = message.fromMe && !isChannel;
    final failed = message.fromMe && message.status == MessageStatus.failed;
    final timeColor = right ? p.bubbleOutTime : p.textSecondary;
    final nameColor = isChannel
        ? RoomAvatar.channelColor
        : ContactAvatar.colorFor(message.senderPubkey);

    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 7),
      decoration: BoxDecoration(
        color: right ? p.bubbleOut : p.bubbleIn,
        gradient: right ? p.bubbleOutGradient : null,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (showName && !right)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  message.senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(
                    color: nameColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (message.reply != null) QuotedReply(preview: message.reply!),
            Text(message.text, style: AppTextStyles.bubble.copyWith(color: p.textPrimary)),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    TimeFormat.clock(message.createdAt),
                    style: AppTextStyles.bubbleTime.copyWith(color: timeColor),
                  ),
                  if (message.fromMe) ...<Widget>[
                    const SizedBox(width: 3),
                    MessageTick(status: message.status, pendingColor: timeColor),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final withAvatar = !isChannel && !right;
        final available = constraints.maxWidth - (withAvatar ? _avatarSize + 6 : 0);
        final factor = isChannel ? 0.93 : (right ? 0.93 : 0.8);
        final column = Column(
          crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: <Widget>[
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: available * factor),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                onLongPress: onLongPress,
                child: bubble,
              ),
            ),
            if (message.reactions.isNotEmpty)
              ReactionChips(reactions: message.reactions, onTap: onReact),
            if (failed)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Text(
                    l10n.notSentTapToResend,
                    style: AppTextStyles.bubbleTime.copyWith(
                      color: AppColors.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        );
        if (!withAvatar) {
          return Align(
            alignment: right ? Alignment.centerRight : Alignment.centerLeft,
            child: column,
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            if (showAvatar)
              ExcludeSemantics(
                child: ContactAvatar(
                  publicKeyHex: message.senderPubkey,
                  name: message.senderName,
                  size: _avatarSize,
                ),
              )
            else
              const SizedBox(width: _avatarSize),
            const SizedBox(width: 6),
            Expanded(child: column),
          ],
        );
      },
    );
  }
}

/// Back, room avatar, name and kind; members (group) or QR (channel).
class _Header extends StatelessWidget {
  const _Header({required this.room, required this.onInfo, required this.onShare});

  final RoomDetails? room;
  final VoidCallback onInfo;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final room = this.room;
    final isGroup = room?.isGroup ?? true;
    final String subtitle;
    if (room == null) {
      subtitle = '';
    } else if (isGroup) {
      subtitle = switch (room.joinState) {
        RoomJoinState.member => l10n.groupMembers(room.members.length),
        RoomJoinState.pending => l10n.roomPendingSubtitle,
        RoomJoinState.declined => l10n.roomDeclinedSubtitle,
        RoomJoinState.removed => l10n.roomRemovedSubtitle,
        RoomJoinState.dissolved => l10n.roomDissolvedSubtitle,
      };
    } else {
      subtitle = room.isOwner ? l10n.publicChannelOnlyYouPost : l10n.publicChannel;
    }
    return Container(
      color: p.background,
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Padding(
            padding: const EdgeInsets.only(right: 5, bottom: 2),
            child: Row(
              children: <Widget>[
                IconButton(
                  tooltip: l10n.back,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                  style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    LucideIcons.chevronLeft,
                    size: 28,
                    color: AppPalette.of(context).accent,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: isGroup ? l10n.groupInfo : l10n.channelInfo,
                    child: InkWell(
                      key: const Key('room-header'),
                      onTap: room == null ? null : onInfo,
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          children: <Widget>[
                            RoomAvatar(isChannel: !isGroup, size: AppDimens.headerAvatar),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    room?.name ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.rowSubtitle.copyWith(
                                      color: AppPalette.of(context).accent,
                                      height: 16 / 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (room != null && isGroup)
                  TextButton.icon(
                    key: const Key('room-members'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      foregroundColor: AppPalette.of(context).accent,
                    ),
                    onPressed: onInfo,
                    icon: const Icon(LucideIcons.users, size: 22),
                    label: Text(
                      '${room.members.length}',
                      semanticsLabel: l10n.members2(room.members.length),
                      style: AppTextStyles.rowTitle.copyWith(
                        color: AppPalette.of(context).accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (room != null && !isGroup) ...<Widget>[
                  IconButton(
                    key: const Key('room-qr'),
                    tooltip: l10n.channelQrCode,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    onPressed: onShare,
                    icon: Icon(LucideIcons.qrCode, size: 22, color: AppPalette.of(context).accent),
                  ),
                  IconButton(
                    key: const Key('room-menu'),
                    tooltip: l10n.channelInfo,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    onPressed: onInfo,
                    icon: Icon(LucideIcons.ellipsisVertical, size: 22, color: p.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Frame 28: a follower cannot post; the bar offers to unfollow.
/// Owner: "N người xin tham gia nhóm · Chạm để duyệt" under the header.
class _RequestsBanner extends StatelessWidget {
  const _RequestsBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).accent.withValues(alpha: 0.12),
      child: InkWell(
        key: const Key('room-requests-banner'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(LucideIcons.userPlus, size: 18, color: AppPalette.of(context).accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.roomRequestsBanner(count),
                  style: AppTextStyles.rowSubtitle.copyWith(color: AppPalette.of(context).accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A group this phone cannot write in (waiting, refused, removed): what is
/// going on and "Rời nhóm" / "Xoá nhóm khỏi máy".
class _GroupStateBar extends StatelessWidget {
  const _GroupStateBar({required this.text, required this.actionLabel, required this.onPressed});

  final String text;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      color: p.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                text,
                key: const Key('room-state-text'),
                textAlign: TextAlign.center,
                style: AppTextStyles.explanation.copyWith(color: p.textSecondary),
              ),
              SizedBox(
                height: AppDimens.buttonHeight,
                child: TextButton(
                  key: const Key('room-state-action'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                  onPressed: onPressed,
                  child: Text(
                    actionLabel,
                    style: AppTextStyles.rowTitle.copyWith(color: AppColors.danger),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnfollowBar extends StatelessWidget {
  const _UnfollowBar({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      color: p.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: SizedBox(
            height: AppDimens.buttonHeight,
            child: TextButton(
              key: const Key('room-unfollow'),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: onPressed,
              child: Text(
                l10n.unfollowChannel2,
                style: AppTextStyles.rowTitle.copyWith(color: AppColors.danger),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The room was left or deleted (from another screen or by a wipe).
class _GoneNotice extends StatelessWidget {
  const _GoneNotice();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          l10n.thisGroupOrChannelIsNo,
          textAlign: TextAlign.center,
          style: AppTextStyles.explanation.copyWith(color: AppPalette.of(context).textSecondary),
        ),
      ),
    );
  }
}
