import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/primary_button.dart';
import '../../nostr/contact_link.dart';
import 'widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';

/// "Tin nhắn mới": start a private chat by pasting the other person's public
/// key (npub, nprofile, nostr: link, 64-char hex or, module 3, the haha://
/// link of a Haha QR code), or by scanning their QR code. Layout of frame 13.
class NewChatPage extends StatefulWidget {
  const NewChatPage({super.key, this.parsePublicKey = ContactLink.parse});

  /// Turns what the user pasted into a lowercase hex public key, or null when
  /// it is not a valid key. Injectable for tests.
  final String? Function(String input)? parsePublicKey;

  @override
  State<NewChatPage> createState() => _NewChatPageState();
}

class _NewChatPageState extends State<NewChatPage> {
  /// Longest input accepted (an nprofile with a few relay hints).
  static const int _maxKeyLength = 1000;
  static const int _maxNameLength = 64;

  /// Below this height (landscape with the keyboard open) the start button
  /// scrolls with the fields instead of taking most of the room.
  static const double _minHeightForPinnedButton = 240;

  final TextEditingController _key = TextEditingController();
  final TextEditingController _name = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _key.dispose();
    _name.dispose();
    super.dispose();
  }

  /// Null when [input] is not a key; a throwing parser counts as invalid.
  String? _parse(String input) {
    final parse = widget.parsePublicKey ?? ContactLink.parse;
    try {
      final hex = parse(input.trim());
      if (hex == null) return null;
      final lower = hex.toLowerCase();
      return RegExp(r'^[0-9a-f]{64}$').hasMatch(lower) ? lower : null;
    } catch (_) {
      return null;
    }
  }

  /// Error text for [input], or null when it is a usable key.
  String? _validate(String input) {
    if (input.trim().isEmpty) return l10n.pasteThePublicKeyOfThe;
    final peer = _parse(input);
    if (peer == null) {
      return l10n.invalidPublicKeyCheckTheNpub;
    }
    if (peer == _myPublicKey()) return l10n.thisIsYourOwnPublicKey;
    return null;
  }

  String? _myPublicKey() {
    try {
      return AppScope.of(context).identity.publicKeyHex.toLowerCase();
    } catch (_) {
      return null;
    }
  }

  Future<void> _paste() async {
    final messenger = ScaffoldMessenger.of(context);
    ClipboardData? data;
    try {
      data = await Clipboard.getData(Clipboard.kTextPlain);
    } catch (_) {
      data = null;
    }
    if (!mounted) return;
    final text = (data?.text ?? '').replaceAll(RegExp(r'\s'), '');
    if (text.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.theClipboardIsEmpty)));
      return;
    }
    final value = text.length > _maxKeyLength ? text.substring(0, _maxKeyLength) : text;
    _key.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _error = _validate(value));
  }

  Future<void> _start() async {
    if (_busy) return;
    final error = _validate(_key.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final peer = _parse(_key.text)!;
    final name = _name.text.trim();
    final s = AppScope.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await s.chats.ensureContact(peer, localName: name.isEmpty ? null : name);
      // The user went back meanwhile: replacing now would replace the chat
      // list instead of this page.
      if (!mounted || !(route?.isCurrent ?? true)) return;
      navigator.pushReplacementNamed(AppRoutes.conversation, arguments: peer);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotCreateTheChatPlease)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.groupedBackground,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.groupedBackground,
        body: DefaultTextStyle(
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: p.textPrimary,
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final pinned = constraints.maxHeight >= _minHeightForPinnedButton;
                final button = Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _key,
                    builder: (context, value, _) => PrimaryButton(
                      label: l10n.startChatting,
                      loading: _busy,
                      onPressed: value.text.trim().isEmpty ? null : _start,
                    ),
                  ),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _TopBar(title: l10n.newMessage),
                    Expanded(child: _buildFields(trailing: pinned ? null : button)),
                    if (pinned) button,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The scrolling part of the page; [trailing] goes at its end.
  Widget _buildFields({Widget? trailing}) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: <Widget>[
        _SectionTitle(l10n.publicKey3, top: 26),
        _KeyField(
          controller: _key,
          hasError: _error != null,
          maxLength: _maxKeyLength,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _start(),
          onPaste: _paste,
        ),
        _Hint(text: _error ?? l10n.pasteThePublicKeyNpubThe, isError: _error != null, bottom: 0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
          child: SecondaryButton(
            label: l10n.pasteFromClipboard,
            icon: LucideIcons.clipboardPaste,
            onPressed: _busy ? null : _paste,
          ),
        ),
        const SizedBox(height: 12),
        // Module 3: opens the scanner (screen 19); a scanned code opens the
        // "Kết nối" sheet, then the chat.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
          child: SecondaryButton(
            key: const Key('new-chat-scan'),
            label: l10n.scanQrCode,
            icon: LucideIcons.scanLine,
            onPressed: _busy
                ? null
                : () => Navigator.pushNamed(
                    context,
                    AppRoutes.qr,
                    arguments: const QrPageArgs(tab: QrPageArgs.scanTab),
                  ),
          ),
        ),
        _SectionTitle(l10n.nicknameOptional),
        _NameField(controller: _name, maxLength: _maxNameLength),
        _Hint(text: l10n.onlySavedOnThisPhoneThe),
        ?trailing,
      ],
    );
  }
}

/// Back chevron and title on the grouped background (frame 13 app bar).
class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SizedBox(
      height: 46,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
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
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White pill field for the key, with paste / clear inside.
class _KeyField extends StatelessWidget {
  const _KeyField({
    required this.controller,
    required this.hasError,
    required this.maxLength,
    required this.onChanged,
    required this.onSubmitted,
    required this.onPaste,
  });

  final TextEditingController controller;
  final bool hasError;
  final int maxLength;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onPaste;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(AppDimens.radius),
          border: hasError ? Border.all(color: AppColors.danger, width: 1.5) : null,
        ),
        padding: const EdgeInsets.only(left: 22, right: 5),
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                key: const Key('new-chat-key'),
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                minLines: 1,
                maxLines: 3,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  LengthLimitingTextInputFormatter(maxLength),
                ],
                style: chatInputStyle.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'npub1…',
                  hintStyle: chatInputStyle.copyWith(color: p.textSecondary),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final empty = value.text.isEmpty;
                return IconButton(
                  tooltip: empty ? l10n.paste : l10n.delete,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                  style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  onPressed: empty
                      ? onPaste
                      : () {
                          controller.clear();
                          onChanged('');
                        },
                  icon: Icon(
                    empty ? LucideIcons.clipboardPaste : LucideIcons.x,
                    size: 20,
                    color: empty ? AppPalette.of(context).accent : p.textSecondary,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.maxLength});

  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(AppDimens.radius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: TextField(
          key: const Key('new-chat-name'),
          controller: controller,
          textCapitalization: TextCapitalization.words,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(maxLength)],
          style: chatInputStyle.copyWith(color: p.textPrimary),
          decoration: InputDecoration(
            isCollapsed: true,
            filled: false,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintText: l10n.exampleMinh,
            hintStyle: chatInputStyle.copyWith(color: p.textSecondary),
          ),
        ),
      ),
    );
  }
}

/// Uppercase gray title above a field (frame 13: 13 SemiBold, spacing 4%).
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.top = 28});

  final String text;

  /// Space above the title.
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(34, top, 34, 8),
      // 16 px high at the normal font size, taller with a large one.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 16),
        child: Text(
          text.toUpperCase(),
          style: AppTextStyles.sectionHeader.copyWith(
            color: AppPalette.of(context).textSecondary,
            letterSpacing: 0.52,
          ),
        ),
      ),
    );
  }
}

/// Gray helper text under a field; red when it is an error.
class _Hint extends StatelessWidget {
  const _Hint({required this.text, this.isError = false, this.bottom = 12});

  final String text;
  final bool isError;

  /// Space below the text.
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(34, 10, 34, bottom),
      child: Text(
        text,
        style: AppTextStyles.rowSubtitle.copyWith(
          color: isError ? AppColors.danger : p.textSecondary,
        ),
      ),
    );
  }
}
