import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/display_name.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../domain/chat_models.dart';
import '../../domain/room_models.dart';
import '../../nostr/nip19.dart';
import 'widgets/room_form_parts.dart';
import '../../l10n/l10n.dart';

/// Frame 11 "Thêm thành viên": paste a public key or tick private chats.
/// With [AddMembersArgs.roomId] the chosen people are invited to that group;
/// without it (while creating a group) the page pops with the chosen keys.
class AddMembersPage extends StatefulWidget {
  const AddMembersPage({super.key, required this.args});

  final AddMembersArgs args;

  @override
  State<AddMembersPage> createState() => _AddMembersPageState();
}

class _AddMembersPageState extends State<AddMembersPage> {
  static const int _maxKeyLength = 1000;

  final TextEditingController _key = TextEditingController();
  StreamSubscription<List<ChatSummary>>? _chatsSub;
  StreamSubscription<RoomDetails?>? _roomSub;
  List<ChatSummary> _contacts = const <ChatSummary>[];

  /// Keys pasted that are not private chats, in the order added.
  final List<String> _extra = <String>[];
  late final Set<String> _selected = <String>{...widget.args.selected};
  RoomDetails? _room;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final k in widget.args.selected) {
      _extra.add(k);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_chatsSub != null) return;
    final s = AppScope.of(context);
    _chatsSub = s.chats.watchChats().listen((chats) {
      if (!mounted) return;
      setState(() {
        _contacts = <ChatSummary>[
          for (final c in chats)
            if (!c.isRoom && !c.isBlocked) c,
        ];
        _extra.removeWhere((k) => _contacts.any((c) => c.peerPubkey == k));
      });
    }, onError: (Object _) {});
    final roomId = widget.args.roomId;
    if (roomId != null) {
      _roomSub = s.rooms.watchRoom(roomId).listen((room) {
        if (mounted) setState(() => _room = room);
      }, onError: (Object _) {});
    }
  }

  @override
  void dispose() {
    _chatsSub?.cancel();
    _roomSub?.cancel();
    _key.dispose();
    super.dispose();
  }

  String? _me() {
    try {
      return AppScope.of(context).identity.publicKeyHex;
    } catch (_) {
      return null;
    }
  }

  bool _isMember(String pubkey) => _room?.members.any((m) => m.pubkey == pubkey) ?? false;

  /// Adds the key typed or pasted in the field.
  void _addTyped() {
    final input = _key.text.trim();
    if (input.isEmpty) return;
    final hex = Nip19.parsePublicKey(input);
    String? error;
    if (hex == null) {
      error = l10n.invalidPublicKeyCheckTheNpub;
    } else if (hex == _me()) {
      error = l10n.thisIsYourOwnPublicKey;
    } else if (_isMember(hex)) {
      error = l10n.thisPersonIsAlreadyInThe;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _error = null;
      _selected.add(hex!);
      if (!_contacts.any((c) => c.peerPubkey == hex) && !_extra.contains(hex)) _extra.add(hex);
      _key.clear();
    });
  }

  Future<void> _paste() async {
    ClipboardData? data;
    try {
      data = await Clipboard.getData(Clipboard.kTextPlain);
    } catch (_) {
      data = null;
    }
    if (!mounted) return;
    final text = (data?.text ?? '').replaceAll(RegExp(r'\s'), '');
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.theClipboardIsEmpty)));
      return;
    }
    _key.text = text.length > _maxKeyLength ? text.substring(0, _maxKeyLength) : text;
    _addTyped();
  }

  /// "Quét mã QR": the QR module's scanner returns the text of a contact QR
  /// (`haha://contact/npub1…`, `nostr:npub1…` or a bare npub).
  Future<void> _scan() async {
    // Untyped: the app's routes are MaterialPageRoute<void>, a typed push
    // would fail its cast. The scanner pops with the text read (a String).
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.qr,
      arguments: const QrPageArgs(tab: QrPageArgs.scanTab, returnResult: true),
    );
    final raw = result is String ? result : null;
    if (!mounted || raw == null) return;
    var text = raw.trim();
    const contactPrefix = 'haha://contact/';
    if (text.toLowerCase().startsWith(contactPrefix)) text = text.substring(contactPrefix.length);
    final end = text.indexOf(RegExp(r'[?#\s]'));
    if (end > 0) text = text.substring(0, end);
    if (text.isEmpty) return;
    _key.text = text.length > _maxKeyLength ? text.substring(0, _maxKeyLength) : text;
    _addTyped();
  }

  void _toggle(String pubkey) {
    if (_isMember(pubkey) || _busy) return;
    setState(() => _selected.contains(pubkey) ? _selected.remove(pubkey) : _selected.add(pubkey));
  }

  Future<void> _done() async {
    if (_busy) return;
    final chosen = <String>[
      for (final c in _contacts)
        if (_selected.contains(c.peerPubkey)) c.peerPubkey,
      for (final k in _extra)
        if (_selected.contains(k)) k,
    ];
    final roomId = widget.args.roomId;
    final navigator = Navigator.of(context);
    if (roomId == null) {
      navigator.pop(chosen);
      return;
    }
    if (chosen.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final added = await AppScope.of(context).rooms.addMembers(roomId, chosen);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.groupKeySentToPeople(added))));
      navigator.pop(chosen);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(roomErrorText(e, fallback: l10n.couldNotAddPleaseTryAgain))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final room = _room;
    final groupName = room?.name ?? widget.args.groupName;
    final subtitle = widget.args.roomId == null
        ? (groupName == null ? l10n.newGroup : l10n.newGroup2(groupName))
        : l10n.members3(groupName ?? l10n.group, room?.members.length ?? 0);
    final count = _selected.where((k) => !_isMember(k)).length;
    final rows = <Widget>[
      for (final k in _extra) _row(k, anonNameFor(k), Nip19.shortNpub(Nip19.encodeNpub(k))),
      for (final c in _contacts)
        _row(c.peerPubkey, c.displayName, Nip19.shortNpub(Nip19.encodeNpub(c.peerPubkey))),
    ];
    return RoomFormScaffold(
      title: l10n.addMembers,
      subtitle: subtitle,
      button: PrimaryButton(
        key: const Key('add-members-done'),
        label: widget.args.roomId == null
            ? (count == 0 ? 'Xong' : l10n.selectPeople(count))
            : l10n.addPeople(count),
        loading: _busy,
        onPressed: widget.args.roomId != null && count == 0 ? null : _done,
      ),
      children: <Widget>[
        const SizedBox(height: 18),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _key,
          builder: (context, value, _) => RoomTextField(
            fieldKey: const Key('add-members-key'),
            controller: _key,
            hintText: l10n.pasteAPublicKeyNpub1,
            maxLength: _maxKeyLength,
            monospace: true,
            noSpaces: true,
            hasError: _error != null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _addTyped(),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FieldIconButton(
                  key: const Key('add-members-scan'),
                  icon: LucideIcons.scanLine,
                  tooltip: l10n.scanQrCode,
                  color: AppPalette.of(context).accent,
                  onPressed: _busy ? null : _scan,
                ),
                if (value.text.isEmpty)
                  FieldIconButton(
                    icon: LucideIcons.clipboardPaste,
                    tooltip: l10n.paste,
                    color: AppPalette.of(context).accent,
                    onPressed: _paste,
                  )
                else
                  FieldIconButton(
                    icon: LucideIcons.plus,
                    tooltip: l10n.add,
                    color: AppPalette.of(context).accent,
                    onPressed: _addTyped,
                  ),
              ],
            ),
          ),
        ),
        if (_error != null) RoomHint(text: _error!, isError: true, bottom: 0),
        RoomSectionTitle(l10n.contacts, top: 22),
        if (rows.isEmpty)
          RoomHint(text: l10n.noPrivateChatsYetPasteThe)
        else
          RoomCard(
            child: Column(
              children: <Widget>[
                for (var i = 0; i < rows.length; i++) ...<Widget>[
                  if (i > 0) Divider(height: 1, indent: 70, color: p.divider),
                  rows[i],
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(String pubkey, String name, String npub) {
    final p = AppPalette.of(context);
    final member = _isMember(pubkey);
    final selected = member || _selected.contains(pubkey);
    final subtitle = member
        ? l10n.alreadyInTheGroup
        : (_selected.contains(pubkey) ? l10n.selected : npub);
    return Opacity(
      opacity: member ? 0.5 : 1,
      child: InkWell(
        key: ValueKey<String>('member-$pubkey'),
        onTap: member ? null : () => _toggle(pubkey),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 16, 9),
          child: Row(
            children: <Widget>[
              ContactAvatar(publicKeyHex: pubkey, name: name, size: 40),
              const SizedBox(width: 14),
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
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              Semantics(
                checked: selected,
                label: selected ? l10n.selected : l10n.notSelected,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppPalette.of(context).accent : null,
                    border: selected ? null : Border.all(color: p.handle, width: 1.5),
                  ),
                  child: selected
                      ? const Icon(LucideIcons.check, size: 15, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
