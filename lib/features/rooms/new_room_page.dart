import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/display_name.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/room_avatar.dart';
import '../../domain/chat_models.dart';
import '../../nostr/nip19.dart';
import 'widgets/room_form_parts.dart';
import '../../l10n/l10n.dart';

enum NewRoomKind { group, channel }

/// Frame 10 "Nhóm mới" (name, members) and frame 24 "Kênh mới" (name,
/// description). The group photo of Figma is left out: Haha sends no
/// images.
class NewRoomPage extends StatefulWidget {
  const NewRoomPage({super.key, required this.kind});

  final NewRoomKind kind;

  @override
  State<NewRoomPage> createState() => _NewRoomPageState();
}

class _NewRoomPageState extends State<NewRoomPage> {
  static const int _maxName = 64;
  static const int _maxAbout = 300;

  final TextEditingController _name = TextEditingController();
  final TextEditingController _about = TextEditingController();
  StreamSubscription<List<ChatSummary>>? _chatsSub;

  /// Names of the private chats, to show chosen members.
  Map<String, String> _names = const <String, String>{};
  List<String> _members = <String>[];
  bool _busy = false;

  bool get _isGroup => widget.kind == NewRoomKind.group;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatsSub ??= AppScope.of(context).chats.watchChats().listen((chats) {
      if (!mounted) return;
      setState(() {
        _names = <String, String>{
          for (final c in chats)
            if (!c.isRoom) c.peerPubkey: c.displayName,
        };
      });
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _chatsSub?.cancel();
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _pickMembers() async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.addMembers,
      arguments: AddMembersArgs(
        groupName: _name.text.trim().isEmpty ? null : _name.text.trim(),
        selected: _members,
      ),
    );
    if (!mounted || result is! List<String>) return;
    setState(() => _members = List<String>.of(result));
  }

  Future<void> _create() async {
    if (_busy || _name.text.trim().isEmpty) return;
    final s = AppScope.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final String id;
      if (_isGroup) {
        id = await s.rooms.createGroup(name: _name.text, members: _members);
      } else {
        id = await s.rooms.createChannel(name: _name.text, about: _about.text);
      }
      if (!mounted || !(route?.isCurrent ?? true)) return;
      navigator.pushReplacementNamed(
        _isGroup ? AppRoutes.groupKey : AppRoutes.channelQr,
        arguments: id,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            roomErrorText(
              e,
              fallback: _isGroup
                  ? l10n.couldNotCreateTheGroupPlease
                  : l10n.couldNotCreateTheChannelPlease,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoomFormScaffold(
      title: _isGroup ? l10n.newGroup : l10n.newChannel,
      button: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _name,
        builder: (context, value, _) => PrimaryButton(
          key: const Key('new-room-create'),
          label: _isGroup ? l10n.createGroup : l10n.createChannel,
          loading: _busy,
          onPressed: value.text.trim().isEmpty ? null : _create,
        ),
      ),
      children: <Widget>[
        const SizedBox(height: 20),
        Center(child: RoomAvatar(isChannel: !_isGroup, size: 88)),
        RoomSectionTitle(_isGroup ? l10n.groupName : l10n.channelName, top: 24),
        RoomTextField(
          fieldKey: const Key('new-room-name'),
          controller: _name,
          hintText: _isGroup ? l10n.exampleProjectTeam : l10n.exampleTeamNews,
          maxLength: _maxName,
          capitalization: TextCapitalization.sentences,
        ),
        if (_isGroup) ..._membersSection() else ..._channelSection(),
      ],
    );
  }

  List<Widget> _membersSection() {
    final p = AppPalette.of(context);
    return <Widget>[
      RoomSectionTitle(l10n.members(_members.length + 1)),
      RoomCard(
        child: Column(
          children: <Widget>[
            InkWell(
              key: const Key('new-group-add-members'),
              onTap: _busy ? null : _pickMembers,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                child: Row(
                  children: <Widget>[
                    Icon(LucideIcons.userPlus, size: 24, color: AppPalette.of(context).accent),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.addMembers,
                        style: AppTextStyles.rowTitle.copyWith(color: AppPalette.of(context).accent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final m in _members) ...<Widget>[
              Divider(height: 1, indent: 18, color: p.divider),
              _MemberRow(
                pubkey: m,
                name: _names[m] ?? anonNameFor(m),
                onRemove: _busy ? null : () => setState(() => _members.remove(m)),
              ),
            ],
          ],
        ),
      ),
      RoomHint(text: l10n.everyoneYouAddGetsTheGroup),
    ];
  }

  List<Widget> _channelSection() {
    return <Widget>[
      RoomSectionTitle(l10n.description),
      RoomTextField(
        fieldKey: const Key('new-room-about'),
        controller: _about,
        hintText: l10n.whatIsThisChannelAboutOptional,
        maxLength: _maxAbout,
        maxLines: 4,
      ),
      RoomSectionTitle(l10n.aboutPublicChannels),
      RoomCard(
        padding: EdgeInsets.fromLTRB(16, 9, 16, 9),
        child: Column(
          children: <Widget>[
            CheckLine(l10n.onlyYouCanPostToThis),
            CheckLine(l10n.anyoneWithTheChannelQrCode),
            CheckLine(l10n.postsArePublicNotEncryptedLike),
          ],
        ),
      ),
    ];
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.pubkey, required this.name, required this.onRemove});

  final String pubkey;
  final String name;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      child: Row(
        children: <Widget>[
          ContactAvatar(publicKeyHex: pubkey, name: name, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                ),
                Text(
                  Nip19.shortNpub(Nip19.encodeNpub(pubkey)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          FieldIconButton(icon: LucideIcons.x, tooltip: l10n.remove(name), onPressed: onRemove),
        ],
      ),
    );
  }
}
