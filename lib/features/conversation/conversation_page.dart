import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/display_name.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/dialog_insets.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../domain/chat_models.dart';
import '../../domain/file_models.dart';
import '../../domain/message_status.dart';
import 'contact_profile_sheet.dart';
import 'npub_format.dart';
import 'widgets/composer.dart';
import 'widgets/conversation_parts.dart';
import 'widgets/file_message_content.dart';
import 'widgets/friend_widgets.dart';
import 'media_player_page.dart';
import 'widgets/message_actions.dart';
import 'widgets/message_bubble.dart';
import 'widgets/notice_line.dart';
import '../../l10n/l10n.dart';

/// Frame 15 "Tin nhắn riêng": one private chat with [peerPubkey].
class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, required this.peerPubkey});

  /// 64-char lowercase hex public key of the other person.
  final String peerPubkey;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> with WidgetsBindingObserver {
  /// Below this height (landscape with the keyboard open) the header is left
  /// out so the messages and the input stay visible. The system back still
  /// works, and the header comes back when the keyboard closes.
  static const double _minHeightForHeader = 260;

  // Only the conversation that set `openChat` last may clear it, so a page
  // disposed after a newer one opened does not reset it.
  static int _nextId = 0;
  static int? _openOwner;
  final int _id = _nextId++;

  final TextEditingController _input = TextEditingController();

  /// 26/11/2026: the message being answered (shown above the composer).
  ChatMessage? _replyTo;
  final ScrollController _scroll = ScrollController();
  AppServices? _s;
  Stream<ContactDetails?>? _contact;
  StreamSubscription<List<ChatMessage>>? _messagesSub;
  List<ChatMessage>? _messages;
  int _incomingCount = -1;
  bool _foreground = true;

  /// Module 2: the file picker or the send sheet is open (no second one).
  bool _picking = false;

  /// The contact as last shown (module 6: friend state for the paperclip).
  ContactDetails? _latestContact;

  String get _peer => widget.peerPubkey;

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
    _contact = s.chats.watchContact(_peer);
    _messagesSub = s.chats
        .watchMessages(_peer)
        .listen(
          _onMessages,
          onError: (Object _) {
            if (mounted) setState(() => _messages ??= const <ChatMessage>[]);
          },
        );
    _markOpen();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Leaving the app with the chat open: notifications for it come back.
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
    s.messaging.openChat = _peer;
    _markRead();
    _ignore(s.notifications.cancelForChat(_peer));
  }

  void _clearOpen() {
    if (_openOwner != _id) return;
    _openOwner = null;
    _s?.messaging.openChat = null;
  }

  void _markRead() => _ignore(_s?.chats.markChatRead(_peer));

  static void _ignore(Future<void>? future) {
    future?.catchError((Object _) {});
  }

  void _onMessages(List<ChatMessage> messages) {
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

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final s = _s!;
    final messenger = ScaffoldMessenger.of(context);
    final replyTo = _replyTo?.messageId;
    _input.clear();
    setState(() => _replyTo = null);
    _scrollToBottom();
    try {
      await s.messaging.sendText(_peer, text, replyTo: replyTo);
    } catch (e) {
      if (!mounted) return;
      if (_input.text.isEmpty) {
        _input.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
      messenger.showSnackBar(
        SnackBar(content: Text(serviceErrorText(e, fallback: l10n.couldNotSendTheMessagePlease))),
      );
    }
  }

  Future<void> _retry(ChatMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (message.fileState == FileState.uploadFailed) {
        // Module 2: the upload failed, no message was sent yet: encrypt (or
        // reuse the encrypted copy) and upload again.
        await _s!.files.retryUpload(message.messageId);
      } else {
        await _s!.messaging.retry(message.messageId);
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(serviceErrorText(e, fallback: l10n.couldNotResendPleaseTryAgain))),
      );
    }
  }

  Future<void> _copy(ChatMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: message.text));
    messenger.showSnackBar(SnackBar(content: Text(l10n.messageCopied)));
  }

  // ---------------------------------------------------------------------------
  // Module 2: files
  // ---------------------------------------------------------------------------

  /// Paperclip: Android file picker, size check, confirm sheet, send.
  /// Module 6: only friends send each other files; otherwise a dialog offers
  /// the friend request (or the accept) instead.
  Future<void> _attach() async {
    if (_picking) return;
    _picking = true;
    final s = _s!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final contact = _latestContact;
      final state = contact?.friendState ?? FriendState.none;
      if (state != FriendState.friends) {
        final go = await showFriendsOnlyDialog(
          context,
          peerName: contact?.displayName ?? anonNameFor(_peer),
          state: state,
        );
        if (!go || !mounted) return;
        if (state == FriendState.requestReceived) {
          await s.messaging.acceptFriendRequest(_peer);
        } else {
          await s.messaging.sendFriendRequest(_peer);
        }
        _scrollToBottom();
        return;
      }
      final picked = await s.files.pickFile();
      if (picked == null || !mounted) return;
      // Checked on the size Android reports, before anything is read.
      if (picked.tooLarge) {
        await showFileTooLargeDialog(context);
        return;
      }
      if (!await showSendFileSheet(context, picked) || !mounted) return;
      _scrollToBottom();
      await s.files.sendFile(_peer, picked);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(serviceErrorText(e, fallback: l10n.couldNotSendTheFilePlease))),
      );
    } finally {
      _picking = false;
    }
  }

  /// Module 6: "Đồng ý" / "Từ chối" on the friend request bar.
  Future<void> _answerFriendRequest(bool accept) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (accept) {
        await _s!.messaging.acceptFriendRequest(_peer);
      } else {
        await _s!.messaging.declineFriendRequest(_peer);
      }
      _scrollToBottom();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(serviceErrorText(e, fallback: l10n.couldNotSendTryAgainLater))),
      );
    }
  }

  /// "Lưu file về máy": decrypts the cached copy into Download/Haha.
  Future<void> _saveFile(ChatMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final location = await _s!.files.saveToDevice(message.messageId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.savedTo(location))));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(serviceErrorText(e, fallback: l10n.couldNotSaveTheFileTry))),
      );
    }
  }

  /// "Tải lại" after a failed or corrupted download.
  Future<void> _retryDownload(ChatMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _s!.files.retryDownload(message.messageId);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(serviceErrorText(e, fallback: l10n.couldNotReceiveItAgainTry))),
      );
    }
  }

  /// Module 7: "Vẫn gửi thẳng" / "Vẫn nhận thẳng" while Tor is on. The
  /// other phone will see this phone's IP address, so ask once more.
  Future<void> _approveDirect(ChatMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        insetPadding: dialogInsetPadding(context),
        title: Text(
          message.fromMe ? l10n.sendDirectlyWhileTorIsOn : l10n.receiveDirectlyWhileTorIsOn,
        ),
        content: Text(l10n.messagesStillGoThroughTorBut),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          TextButton(
            key: const Key('approve-direct-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(message.fromMe ? l10n.sendDirectlyAnyway : l10n.receiveDirectlyAnyway),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await _s!.files.approveDirect(message.messageId);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(serviceErrorText(e, fallback: l10n.couldNotConnectDirectlyTryAgain)),
        ),
      );
    }
  }

  /// "Huỷ gửi": deletes a file message that was not sent yet.
  Future<void> _cancelUpload(ChatMessage message) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _s!.files.cancelUpload(message.messageId);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotCancelPleaseTryAgain)));
    }
  }

  Future<void> _showMessageActions(ChatMessage message) async {
    final failed = message.fromMe && message.status.canRetry;
    // Module 2: a file not sent yet can be dropped. Module 7: a file has no
    // link any more (it goes straight between the phones), nothing to copy.
    final draft =
        message.fromMe &&
        (message.fileState == FileState.preparing || message.fileState == FileState.uploadFailed);
    final canCopy = message.text.isNotEmpty && !message.isFile;
    // 26/11/2026: answer or react (not a draft that was never sent).
    final canAnswer = !draft && !message.messageId.startsWith('local-') && !message.isNotice;
    String? picked;
    final action = await showRoundedSheet<_MessageAction>(
      context,
      (sheetContext) => SafeArea(
        top: false,
        // Scrolls when taller than the screen (landscape, large font size).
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
              if (canCopy)
                SheetActionRow(
                  icon: LucideIcons.copy,
                  label: l10n.copy,
                  onTap: () => Navigator.of(sheetContext).pop(_MessageAction.copy),
                ),
              if (draft)
                SheetActionRow(
                  icon: LucideIcons.x,
                  label: l10n.cancelSending,
                  destructive: true,
                  onTap: () => Navigator.of(sheetContext).pop(_MessageAction.cancelUpload),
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
      case _MessageAction.cancelUpload:
        await _cancelUpload(message);
      case _MessageAction.reply:
        setState(() => _replyTo = message);
      case _MessageAction.react:
        final emoji = picked;
        if (emoji != null) await _react(message, emoji);
    }
  }

  /// 26/11/2026: [emoji] on [message]; the same emoji again takes it back.
  Future<void> _react(ChatMessage message, String emoji) async {
    final messenger = ScaffoldMessenger.of(context);
    final send = myReaction(message.reactions) == emoji ? '' : emoji;
    try {
      await _s!.messaging.sendReaction(_peer, message.messageId, send);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.thatDidNotWorkPleaseTry)));
    }
  }

  void _openProfile() => showContactProfileSheet(context, peerPubkey: _peer);

  Future<void> _toggleFavorite(ContactDetails? contact) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _s!.chats.setFavorite(_peer, !(contact?.isFavorite ?? false));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.thatDidNotWorkPleaseTry)));
    }
  }

  Future<void> _unblock() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _s!.chats.setBlocked(_peer, false);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotUnblockPleaseTryAgain)));
    }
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
              builder: (context, constraints) => StreamBuilder<ContactDetails?>(
                stream: _contact,
                builder: (context, snapshot) {
                  final contact = snapshot.data;
                  _latestContact = contact;
                  final name = contact?.displayName ?? anonNameFor(_peer);
                  final npub = contact?.npub ?? npubOf(_peer);
                  final height = constraints.maxHeight;
                  final roomy = height >= _minHeightForHeader;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (roomy)
                        _Header(
                          peer: _peer,
                          name: name,
                          subtitle: shortNpub(npub),
                          favorite: contact?.isFavorite ?? false,
                          onOpenProfile: _openProfile,
                          onToggleFavorite: () => _toggleFavorite(contact),
                        )
                      else
                        SizedBox(height: MediaQuery.paddingOf(context).top),
                      Expanded(child: _buildMessages(name)),
                      // Module 6: the peer asked to be friends.
                      if (contact != null &&
                          !contact.isBlocked &&
                          contact.friendState == FriendState.requestReceived)
                        FriendRequestBar(
                          peerName: name,
                          onAccept: () => _answerFriendRequest(true),
                          onDecline: () => _answerFriendRequest(false),
                        ),
                      if (_replyTo != null && !(contact?.isBlocked ?? false))
                        ReplyBar(
                          name: _replyTo!.fromMe ? l10n.you : name,
                          text: _replyTo!.isFile ? _replyTo!.attachment!.fileName : _replyTo!.text,
                          onCancel: () => setState(() => _replyTo = null),
                        ),
                      if (contact?.isBlocked ?? false)
                        BlockedBar(onUnblock: _unblock)
                      else
                        Composer(
                          controller: _input,
                          onSend: _send,
                          maxLines: _composerLines(context, height),
                          onAttach: _attach,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Lines of the input before it scrolls: 5, fewer when the input would
  /// take more than half of [height] (landscape with the keyboard open).
  static int _composerLines(BuildContext context, double height) {
    final line =
        MediaQuery.textScalerOf(context).scale(inputTextStyle.fontSize!) * inputTextStyle.height!;
    final lines = ((height / 2 - Composer.chromeHeight) / line).floor();
    return lines.clamp(1, Composer.defaultMaxLines);
  }

  /// [name] is the peer's name, used by notice lines (module 3).
  Widget _buildMessages(String name) {
    final messages = _messages;
    if (messages == null) return const SizedBox.shrink();
    final items = _buildItems(messages, name);
    // Position in the reversed list of each item, so a bubble keeps its
    // element (and a long press in progress) when a new message comes in.
    final indexOf = <Key, int>{
      for (var i = 0; i < items.length; i++) items[i].key!: items.length - 1 - i,
    };
    // In landscape the navigation bar can be at the side.
    final side = MediaQuery.paddingOf(context);
    // Reversed so the newest message sits at the bottom and stays there when
    // new ones arrive; shrink-wrapped and aligned to the top so a short chat
    // starts under the header like in Figma.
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

  /// Oldest first: the end-to-end notice, then each day header and its messages.
  List<Widget> _buildItems(List<ChatMessage> messages, String name) {
    final now = DateTime.now();
    final items = <Widget>[
      ChatPill(
        key: ValueKey<String>('e2e'),
        icon: LucideIcons600.lock,
        text: l10n.privateMessagesAreEndToEnd,
      ),
    ];
    DateTime? lastDay;
    for (final m in messages) {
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
      final failed = m.fromMe && m.status.canRetry;
      // Module 3: "Bạn đã xác nhận khoá của ..." is a line, not a bubble.
      if (m.isNotice) {
        items.add(
          NoticeLine(
            key: ValueKey<String>('msg-${m.messageId}'),
            message: m,
            peerName: name,
            onRetry: failed ? () => _retry(m) : null,
          ),
        );
        continue;
      }
      items.add(
        MessageBubble(
          key: ValueKey<String>('msg-${m.messageId}'),
          message: m,
          onTap: failed ? () => _showMessageActions(m) : () {},
          onLongPress: () => _showMessageActions(m),
          fileProgress: _s!.files.progress,
          fileIssues: _s!.files.issues,
          onSaveFile: () => _saveFile(m),
          onRetryDownload: () => _retryDownload(m),
          onCancelUpload: () => _cancelUpload(m),
          onApproveDirect: () => _approveDirect(m),
          onLoadImagePreview: () => _s!.files.imagePreview(m.messageId),
          onPlay: m.attachment == null
              ? null
              : () => openMediaPlayer(context, m.messageId, m.attachment!),
          onReact: (emoji) => _react(m, emoji),
        ),
      );
    }
    return items;
  }
}

enum _MessageAction { retry, copy, cancelUpload, reply, react }

/// Back, avatar, name and short npub; the favorite star and the menu.
class _Header extends StatelessWidget {
  const _Header({
    required this.peer,
    required this.name,
    required this.subtitle,
    required this.favorite,
    required this.onOpenProfile,
    required this.onToggleFavorite,
  });

  final String peer;
  final String name;
  final String subtitle;
  final bool favorite;
  final VoidCallback onOpenProfile;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      color: p.background,
      child: SafeArea(
        bottom: false,
        // 58 and 48 px as in Figma; taller with a large font size.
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
                  icon: Icon(LucideIcons.chevronLeft, size: 28, color: AppPalette.of(context).accent),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: l10n.sProfile(name),
                    child: InkWell(
                      key: const Key('conversation-header'),
                      onTap: onOpenProfile,
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          children: <Widget>[
                            ContactAvatar(
                              publicKeyHex: peer,
                              name: name,
                              size: AppDimens.headerAvatar,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    name,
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
                IconButton(
                  tooltip: favorite ? l10n.removeFromFavorites : l10n.addToFavorites,
                  // Icon 12 px left of the menu icon, as in Figma.
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 1),
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                  style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  onPressed: onToggleFavorite,
                  icon: favorite
                      ? const FilledStar(size: 22)
                      : Icon(LucideIcons.star, size: 22, color: p.textSecondary),
                ),
                IconButton(
                  tooltip: l10n.contactInfo,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                  style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  onPressed: onOpenProfile,
                  icon: Icon(LucideIcons.ellipsisVertical, size: 22, color: p.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
