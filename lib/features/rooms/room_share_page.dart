import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/qr_code_view.dart';
import '../../core/widgets/room_avatar.dart';
import '../../domain/qr_models.dart';
import '../../domain/room_models.dart';
import 'widgets/room_form_parts.dart';
import '../../l10n/l10n.dart';

/// "HAHA-7KQ2M-9XD4P…W3FT2": the start and end of a long code (the copy
/// button copies all of it).
String shortRoomCode(String code) {
  if (code.length <= 26) return code;
  return '${code.substring(0, 16)}…${code.substring(code.length - 6)}';
}

/// Frame 12 "Khoá nhóm" and frame 25 "Mã QR kênh": the QR code of the group
/// key or channel code, the code itself with a copy button, and share.
/// Shown right after creating a room, and from the room's menu.
class RoomSharePage extends StatefulWidget {
  const RoomSharePage({super.key, required this.roomId, this.fromRoom = false});

  final String roomId;

  /// Opened from the room: no "Vào nhóm" button.
  final bool fromRoom;

  @override
  State<RoomSharePage> createState() => _RoomSharePageState();
}

class _RoomSharePageState extends State<RoomSharePage> {
  static const double _qrSize = 200;

  StreamSubscription<RoomDetails?>? _sub;
  RoomDetails? _room;
  bool _loaded = false;
  bool _sharing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sub ??= AppScope.of(context).rooms.watchRoom(widget.roomId).listen((room) {
      if (mounted) {
        setState(() {
          _room = room;
          _loaded = true;
        });
      }
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _copy(RoomDetails room) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: room.shareCode));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(room.isGroup ? l10n.groupKeyCopied : l10n.channelCodeCopied)),
      );
  }

  Future<void> _share(RoomDetails room) async {
    if (_sharing) return;
    final s = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final link = s.rooms.shareLink(room);
    setState(() => _sharing = true);
    try {
      final png = await renderQrPng(
        data: link,
        title: room.name,
        caption: room.isGroup ? l10n.hahaGroupKey : l10n.hahaChannel,
      );
      final text = room.isGroup
          ? l10n.joinTheGroupOnHahaOr(room.name, link, room.shareCode)
          : l10n.followTheChannelOnHahaChannel(room.name, link, room.shareCode);
      await s.qr.shareImage(
        png,
        fileName: room.isGroup ? 'haha-group-key.png' : 'haha-channel.png',
        text: text,
      );
    } catch (e) {
      if (!mounted) return;
      final error = e is QrPlatformException ? e.error : QrPlatformError.failed;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error == QrPlatformError.noActivity
                  ? l10n.noAppToShareWithCopy
                  : l10n.couldNotShareCopyTheCode,
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _open(RoomDetails room) {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.room, (route) => route.isFirst, arguments: room.roomId);
  }

  @override
  Widget build(BuildContext context) {
    final room = _room;
    final isGroup = room?.isGroup ?? true;
    final title = isGroup ? l10n.groupKey : l10n.channelQrCode;
    if (room == null) {
      return RoomFormScaffold(
        title: title,
        children: <Widget>[
          if (_loaded)
            RoomHint(text: l10n.thisGroupOrChannelIsNo)
          else
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
            ),
        ],
      );
    }
    final p = AppPalette.of(context);
    final link = AppScope.of(context).rooms.shareLink(room);
    final subtitle = isGroup ? l10n.groupMembers(room.members.length) : l10n.publicChannel;
    return RoomFormScaffold(
      title: title,
      action: IconButton(
        key: const Key('room-share-action'),
        tooltip: l10n.share,
        onPressed: _sharing ? null : () => _share(room),
        icon: Icon(LucideIcons.share2, size: 22, color: AppPalette.of(context).accent),
      ),
      button: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PrimaryButton(
            key: const Key('room-share-button'),
            label: isGroup ? l10n.shareKey : l10n.shareChannelCode,
            icon: LucideIcons.share2,
            loading: _sharing,
            onPressed: () => _share(room),
          ),
          if (!widget.fromRoom) ...<Widget>[
            const SizedBox(height: 12),
            SecondaryButton(
              key: const Key('room-share-open'),
              label: isGroup ? l10n.openGroup2 : l10n.openChannel2,
              onPressed: () => _open(room),
            ),
          ],
        ],
      ),
      children: <Widget>[
        const SizedBox(height: 12),
        Center(child: RoomAvatar(isChannel: !isGroup, purple: true, size: 72)),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
          child: Text(
            room.name,
            textAlign: TextAlign.center,
            style: AppTextStyles.largeTitle.copyWith(color: p.textPrimary),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(color: p.textSecondary),
        ),
        const SizedBox(height: 18),
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              // Always white so every camera reads it, also in dark mode.
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radius),
            ),
            child: QrCodeView(
              data: link,
              size: _qrSize,
              semanticLabel: isGroup ? l10n.groupKeyQrCode : l10n.channelQrCode,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Material(
            color: p.card,
            borderRadius: BorderRadius.circular(AppDimens.radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('room-share-copy'),
              onTap: () => _copy(room),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 11, 14, 11),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        shortRoomCode(room.shareCode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: roomFieldStyle.copyWith(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      button: true,
                      label: l10n.copy,
                      child: Icon(LucideIcons.copy, size: 20, color: AppPalette.of(context).accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(34, 12, 34, 12),
          child: Text(
            isGroup
                ? l10n.anyoneWithThisKeyCanAsk
                : (room.isOwner ? l10n.anyoneWhoScansThisCodeCan : l10n.anyoneWhoScansThisCodeCan2),
            textAlign: TextAlign.center,
            style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
          ),
        ),
      ],
    );
  }
}
