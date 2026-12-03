import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/dialog_insets.dart';
import '../../../domain/relay_models.dart';
import '../../../l10n/l10n.dart';

/// Module 8: hộp "Thêm relay". Người dùng gõ địa chỉ dạng nào cũng được
/// (`relay.example.com`, `wss://...`, `ws://10.0.2.2:7000`, `https://...`),
/// Haha thử kết nối và thử gửi một tin tạm (như khi tự tìm relay). Relay đạt
/// thì thêm ngay. Không kết nối được thì không thêm (báo lỗi dưới ô nhập).
/// Kết nối được nhưng không nhận tin của người lạ (relay riêng, trả phí) thì
/// báo rõ và cho chọn "Vẫn thêm". Trả về địa chỉ đã thêm, null khi huỷ.
Future<String?> showAddRelayDialog(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _AddRelayDialog());

/// Module 8: hỏi trước khi bỏ một relay tự thêm. true khi đồng ý.
Future<bool> confirmRemoveRelay(BuildContext context, String host) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      insetPadding: dialogInsetPadding(dialogContext),
      title: Text(l10n.removeThisRelay),
      content: Text(l10n.hahaWillDisconnectFromAndRemove(host)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('relay-remove-confirm'),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.removeRelay2),
        ),
      ],
    ),
  );
  return ok ?? false;
}

class _AddRelayDialog extends StatefulWidget {
  const _AddRelayDialog();

  @override
  State<_AddRelayDialog> createState() => _AddRelayDialogState();
}

class _AddRelayDialogState extends State<_AddRelayDialog> {
  final TextEditingController _input = TextEditingController();
  bool _busy = false;
  String? _error;

  /// Kết quả kiểm tra không đạt: hỏi "Vẫn thêm".
  RelayCheck? _warning;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_busy) return;
    final relays = AppScope.of(context).relays;
    setState(() {
      _busy = true;
      _error = null;
      _warning = null;
    });
    try {
      final check = await relays.checkRelay(_input.text);
      if (!mounted) return;
      if (check.ok) {
        await relays.addUserRelay(check.url, check: check);
        if (mounted) Navigator.of(context).pop(check.url);
        return;
      }
      setState(() {
        _busy = false;
        // Chưa kết nối được: không cho thêm.
        if (check.reachable) {
          _warning = check;
        } else {
          _error = RelayCheck.unreachableMessage;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is RelayListException ? e.message : l10n.couldNotCheckTheRelayTry;
      });
    }
  }

  Future<void> _addAnyway() async {
    final check = _warning;
    if (check == null || _busy) return;
    setState(() => _busy = true);
    try {
      await AppScope.of(context).relays.addUserRelay(check.url, check: check);
      if (mounted) Navigator.of(context).pop(check.url);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _warning = null;
        _error = e is RelayListException ? e.message : l10n.couldNotAddTheRelayTry;
      });
    }
  }

  /// Chỉ dùng cho relay đã kết nối được ([RelayCheck.reachable]).
  static String warningText(RelayCheck check) => l10n.thisRelayDoesNotAcceptMessages;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final warning = _warning;
    return AlertDialog(
      insetPadding: dialogInsetPadding(context),
      title: Text(l10n.addRelay),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              key: const Key('relay-add-field'),
              controller: _input,
              enabled: !_busy,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              maxLength: RelayLimits.maxUrlLength,
              onChanged: (_) {
                if (_warning != null || _error != null) {
                  setState(() {
                    _warning = null;
                    _error = null;
                  });
                }
              },
              onSubmitted: (_) => _check(),
              decoration: InputDecoration(
                hintText: 'wss://relay.example.com',
                errorText: _error,
                errorMaxLines: 3,
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            if (_busy && warning == null)
              Row(
                children: <Widget>[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: AppPalette.of(context).accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.checkingTheRelay,
                      style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                    ),
                  ),
                ],
              )
            else if (warning != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  warningText(warning),
                  key: const Key('relay-add-warning'),
                  style: AppTextStyles.rowSubtitle.copyWith(color: AppColors.warning),
                ),
              )
            else
              Text(
                l10n.typeTheAddressInAnyForm,
                style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        if (warning != null)
          TextButton(
            key: const Key('relay-add-anyway'),
            onPressed: _busy ? null : _addAnyway,
            child: Text(l10n.addAnyway),
          )
        else
          TextButton(
            key: const Key('relay-add-confirm'),
            onPressed: _busy ? null : _check,
            child: Text(l10n.checkAndAdd),
          ),
      ],
    );
  }
}
