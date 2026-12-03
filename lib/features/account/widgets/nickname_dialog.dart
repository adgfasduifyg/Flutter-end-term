import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/dialog_insets.dart';
import '../../../l10n/l10n.dart';

/// Longest nickname accepted (it travels inside encrypted messages).
const int maxNicknameLength = 32;

/// Asks for a new nickname. Returns the typed text (empty means "use the
/// default name") or null when cancelled.
Future<String?> showNicknameDialog(
  BuildContext context, {
  required String current,
  required String defaultName,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _NicknameDialog(current: current, defaultName: defaultName),
  );
}

class _NicknameDialog extends StatefulWidget {
  const _NicknameDialog({required this.current, required this.defaultName});

  final String current;
  final String defaultName;

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AlertDialog(
      // Scrolls in a short window (keyboard open in landscape, large font).
      scrollable: true,
      insetPadding: dialogInsetPadding(context),
      title: Text(l10n.changeNickname),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: maxNicknameLength,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _save(),
            style: AppTextStyles.fieldValue.copyWith(
              color: p.textPrimary,
              letterSpacing: 0,
              height: 1.25,
            ),
            // The page gray, so the field stays visible on the dark dialog.
            decoration: InputDecoration(
              hintText: widget.defaultName,
              counterText: '',
              fillColor: p.groupedBackground,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.leaveEmptyToUseTheDefault(widget.defaultName),
            style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppPalette.of(context).accent),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
