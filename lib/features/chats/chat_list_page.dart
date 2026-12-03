import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_actions.dart';
import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/haha_logo.dart';
import '../../core/widgets/icon_circle.dart';
import '../../core/widgets/primary_button.dart';
import '../../domain/chat_models.dart';
import 'chat_merge.dart';
import 'chat_search.dart';
import 'create_sheet.dart';
import 'widgets/chat_actions_sheet.dart';
import 'widgets/chat_row.dart';
import 'widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';

/// Frame 08 "Đoạn chat": all private chats, groups and channels (module 4),
/// newest first, favorites on top.
class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  /// Below this height (landscape with the keyboard open, split screen) the
  /// header is left out so the search field and some rows stay visible.
  static const double _minHeightForHeader = 220;

  final TextEditingController _search = TextEditingController();
  StreamSubscription<List<ChatSummary>>? _chatsSub;
  StreamSubscription<List<ChatSummary>>? _roomsSub;
  List<ChatSummary>? _chats;
  List<ChatSummary> _rooms = const <ChatSummary>[];
  bool _chatsFailed = false;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_chatsSub != null) return;
    final s = AppScope.of(context);
    _chatsSub = s.chats.watchChats().listen(
      (chats) {
        if (mounted) setState(() => _chats = chats);
      },
      onError: (Object _) {
        if (mounted) setState(() => _chatsFailed = true);
      },
    );
    // Module 4: groups and channels. Without them the private chats still show.
    _roomsSub = s.rooms.watchRooms().listen((rooms) {
      if (mounted) setState(() => _rooms = rooms);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _chatsSub?.cancel();
    _roomsSub?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _open(ChatSummary chat) {
    Navigator.of(
      context,
    ).pushNamed(chat.isRoom ? AppRoutes.room : AppRoutes.conversation, arguments: chat.peerPubkey);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.background,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.background,
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final roomy = constraints.maxHeight >= _minHeightForHeader;
                return Stack(
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (roomy) ...<Widget>[const _Header(), const SizedBox(height: 3.5)],
                        _SearchField(
                          controller: _search,
                          onChanged: (v) => setState(() => _query = v),
                        ),
                        const SizedBox(height: 12.5),
                        Expanded(child: _buildList()),
                      ],
                    ),
                    // Left out too when there is no room: it would cover the
                    // search field.
                    if (roomy)
                      Positioned(
                        right: 20,
                        bottom: 24 + MediaQuery.paddingOf(context).bottom,
                        child: _ComposeButton(onPressed: () => showCreateSheet(context)),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    final direct = _chats;
    if (direct == null) {
      if (_chatsFailed) return _Message(text: l10n.couldNotLoadTheChatList);
      return const SizedBox.shrink();
    }
    final all = mergeChatLists(direct, _rooms);
    if (all.isEmpty) {
      return _EmptyState(onStart: () => Navigator.of(context).pushNamed(AppRoutes.newChat));
    }
    final chats = filterChats(all, _query);
    if (chats.isEmpty) return _Message(text: l10n.noChatsFound);
    final now = DateTime.now();
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Position of each chat, so a row keeps its element (and a tap in
    // progress) when a new message moves it.
    final indexOf = <String, int>{for (var i = 0; i < chats.length; i++) chats[i].peerPubkey: i};
    return ListView.separated(
      padding: EdgeInsets.only(bottom: bottom + 100),
      itemCount: chats.length,
      findItemIndexCallback: (key) => key is ValueKey<String> ? indexOf[key.value] : null,
      separatorBuilder: (context, _) =>
          Divider(height: 1, indent: 80, color: AppPalette.of(context).divider),
      itemBuilder: (context, i) {
        final chat = chats[i];
        return ChatRow(
          key: ValueKey<String>(chat.peerPubkey),
          chat: chat,
          now: now,
          onTap: () => _open(chat),
          onLongPress: () => showChatActionsSheet(context, chat),
        );
      },
    );
  }
}

/// Logo (tap: About and Settings, like the Figma prototype), title (or
/// "Đang kết nối…") and the account button.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final messaging = AppScope.of(context).messaging;
    return SizedBox(
      height: 54,
      child: Padding(
        // Content centered 26 px below the top, like the Figma app bar.
        // The logo has a 44 px tap box around its 36 px circle, hence 12 + 4.
        padding: const EdgeInsets.fromLTRB(12, 0, 11, 2),
        child: Row(
          children: <Widget>[
            HahaLogo(
              size: AppDimens.appBarLogo,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
              onTripleTap: () => AppActions.panicWipe(context),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ValueListenableBuilder<ConnectionStatus>(
                valueListenable: messaging.connectionStatus,
                builder: (context, status, _) {
                  final style = AppTextStyles.largeTitle.copyWith(color: p.textPrimary);
                  if (status == ConnectionStatus.connected) {
                    return Text(
                      l10n.chats,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    );
                  }
                  return Row(
                    children: <Widget>[
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          l10n.connecting,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            _CircleAction(
              icon: LucideIcons.user,
              tooltip: l10n.account,
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.account),
            ),
          ],
        ),
      ),
    );
  }
}

/// 34 px light blue circle with a blue icon, in a 44 px tap target.
class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: 22,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: p.iconCircle, shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: AppPalette.of(context).accent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded "Tìm kiếm" field (39 px high inside a 44 px tap area).
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // 44 px, taller when a large font size needs it (the field has 12.5 px
    // above and below the text).
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(chatInputStyle.fontSize!) * chatInputStyle.height!;
    final height = math.max(44.0, lineHeight + 24);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              top: (44 - AppDimens.searchHeight) / 2,
              bottom: (44 - AppDimens.searchHeight) / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: p.field,
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                ),
              ),
            ),
            Row(
              children: <Widget>[
                const SizedBox(width: 14),
                Icon(LucideIcons.search, size: 18, color: p.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: chatInputStyle.copyWith(color: p.textPrimary),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      // Fills the 44 px row so the whole pill height is tappable.
                      contentPadding: const EdgeInsets.symmetric(vertical: 12.5),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: l10n.search,
                      hintStyle: chatInputStyle.copyWith(color: p.textSecondary),
                    ),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox(width: 14);
                    return IconButton(
                      tooltip: l10n.clearSearch,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                      icon: Icon(LucideIcons.x, size: 18, color: p.textSecondary),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Round blue "write" button at the bottom right (opens frame 09).
class _ComposeButton extends StatelessWidget {
  const _ComposeButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: l10n.newText,
      child: Semantics(
        button: true,
        label: l10n.newText,
        excludeSemantics: true,
        child: Container(
          width: AppDimens.fabSize,
          height: AppDimens.fabSize,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(color: Color(0x2E000000), blurRadius: 12, offset: Offset(0, 4)),
            ],
          ),
          child: Material(
            color: AppPalette.of(context).accent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(gradient: AppPalette.of(context).accentGradient),
              child: InkWell(
                onTap: onPressed,
                child: const Icon(LucideIcons.squarePen, size: 24, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// No chat yet: explains how to start and offers the button.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.onboardingPadding),
        child: ConstrainedBox(
          // Never negative: the list can be very short in landscape with the
          // keyboard open.
          constraints: BoxConstraints(minHeight: math.max(0, constraints.maxHeight - 120)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const IconCircle(icon: LucideIcons.messageCircle, size: 96, iconSize: 44),
              const SizedBox(height: 20),
              Text(
                l10n.noChatsYet,
                textAlign: TextAlign.center,
                style: AppTextStyles.largeTitle.copyWith(color: p.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.pasteThePublicKeyNpubOf,
                textAlign: TextAlign.center,
                style: AppTextStyles.explanation.copyWith(color: p.textSecondary),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: l10n.startANewChat,
                icon: LucideIcons.squarePen,
                onPressed: onStart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.chatPreview.copyWith(color: AppPalette.of(context).textSecondary),
      ),
    );
  }
}
