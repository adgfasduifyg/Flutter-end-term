import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/file_size_format.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/dialog_insets.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../domain/chat_models.dart';
import '../../../domain/file_models.dart';
import 'conversation_parts.dart';
import '../../../l10n/l10n.dart';

/// Module 2 + 7: phần bên trong bong bóng của một tin nhắn file.
///
/// Ảnh (JPEG, PNG, GIF, WebP, BMP tới 25 MB) hiện ngay phía trên, giải mã
/// vào RAM bằng [loadPreview] khi file đã sẵn sàng (bên nhận: đã nhận xong;
/// bên gửi: đã mã hoá); GIF tự chuyển động. Chạm vào ảnh để xem toàn màn
/// hình ([ImageViewerPage]). Ảnh xem trước không được lưu ra thư mục nào.
///
/// Hình tròn có biểu tượng theo loại file, tên file, kích thước và trạng thái
/// (file đi THẲNG giữa hai máy, module 7):
/// * Bên gửi: "Đang mã hoá" (chạm vào vòng tiến độ để huỷ gửi), "Chờ người
///   nhận mở Haha", "Đang nối thẳng", "Đang gửi thẳng 45%", rồi "Đã gửi tới
///   máy người nhận". Nút "Lưu file về máy" khi máy còn giữ khối.
/// * Bên nhận: "Chờ máy người gửi mở Haha", "Đang nhận 45%", "Đang kiểm
///   tra", rồi nút "Lưu file về máy" (chỉ lúc này mới giải mã). Lỗi: nút
///   "Nhận lại"; hết 72 giờ: chữ xám "File đã hết hạn"; người lạ: "Chỉ nhận
///   file từ bạn bè".
/// * Khi "Mạng Tor" bật ([DirectTransferIssue.needsApprovalTor]): nút "Vẫn
///   gửi thẳng" / "Vẫn nhận thẳng" ([onApproveDirect]).
///
/// Tiến độ đến từ [FileTransferService.progress] và [FileTransferService.issues];
/// chỉ phần này vẽ lại khi phần trăm đổi, không phải cả danh sách tin nhắn.
class FileMessageContent extends StatelessWidget {
  const FileMessageContent({
    super.key,
    required this.message,
    required this.progress,
    this.issues,
    this.onSave,
    this.onRetryDownload,
    this.onCancelUpload,
    this.onApproveDirect,
    this.loadPreview,
    this.onPlay,
  });

  /// Chiều rộng của thẻ file (nhỏ hơn khi bong bóng hẹp hơn). Cố định để
  /// thanh tiến độ và nút có chỗ, kể cả khi tên file ngắn.
  static const double preferredWidth = 252;

  static final ValueListenable<Map<String, DirectTransferIssue>> _noIssues =
      ValueNotifier<Map<String, DirectTransferIssue>>(const <String, DirectTransferIssue>{});

  final ChatMessage message;
  final ValueListenable<Map<String, FileProgress>> progress;

  /// Module 7: vì sao file chưa chuyển được ([FileTransferService.issues]).
  final ValueListenable<Map<String, DirectTransferIssue>>? issues;
  final VoidCallback? onSave;
  final VoidCallback? onRetryDownload;
  final VoidCallback? onCancelUpload;

  /// Module 7: "Vẫn gửi thẳng" / "Vẫn nhận thẳng" khi Tor đang bật.
  final VoidCallback? onApproveDirect;

  /// Giải mã ảnh để xem trước ([FileTransferService.imagePreview]); null thì
  /// không xem trước.
  final Future<Uint8List?> Function()? loadPreview;

  /// 26/11/2026: opens the video / audio player; null hides "Phát".
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: preferredWidth,
      child: ValueListenableBuilder<Map<String, DirectTransferIssue>>(
        valueListenable: issues ?? _noIssues,
        builder: (context, allIssues, _) => ValueListenableBuilder<Map<String, FileProgress>>(
          valueListenable: progress,
          builder: (context, all, _) =>
              _build(context, all[message.messageId], allIssues[message.messageId]),
        ),
      ),
    );
  }

  /// Trạng thái của bên gửi mà máy còn giữ khối mã hoá (lưu về máy được).
  static const Set<FileState> _senderHasBlob = <FileState>{
    FileState.uploaded,
    FileState.transferred,
    FileState.expired,
  };

  Widget _build(BuildContext context, FileProgress? progress, DirectTransferIssue? issue) {
    final p = AppPalette.of(context);
    final attachment = message.attachment!;
    final state = message.fileState;
    final view = _FileView.of(message, progress, issue);
    final secondary = message.fromMe ? p.bubbleOutTime : p.textSecondary;
    final statusColor = view.danger ? AppColors.danger : secondary;
    final canSave = message.fromMe ? _senderHasBlob.contains(state) : state == FileState.downloaded;
    final saving = progress?.step == FileStep.saving;
    final canRetry =
        !message.fromMe && (state == FileState.downloadFailed || state == FileState.corrupted);
    final canApprove =
        progress == null && issue == DirectTransferIssue.needsApprovalTor && view.approvable;
    final size = FileSizeFormat.format(attachment.size);
    final status = view.status;
    final load = loadPreview;
    // Bên gửi: khối đã mã hoá (có mã băm). Bên nhận: đã tự tải về.
    final previewReady = message.fromMe
        ? attachment.blobSha256 != null && state != FileState.none
        : state == FileState.downloaded;

    return Semantics(
      container: true,
      label: l10n.file(attachment.fileName, size, status == null ? '' : ', $status'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (load != null && attachment.isPreviewableImage)
            _ImagePreview(
              key: ValueKey<String>('preview-${message.messageId}'),
              messageId: message.messageId,
              fileName: attachment.fileName,
              ready: previewReady,
              load: load,
            ),
          Row(
            children: <Widget>[
              _FileIcon(
                icon: view.icon ?? fileIconFor(attachment.mimeType),
                muted: view.muted,
                busy: view.busy,
                fraction: progress?.fraction,
                // Chạm vào vòng tiến độ của file đang gửi để huỷ (như Telegram).
                onCancel: message.fromMe && state == FileState.preparing ? onCancelUpload : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        attachment.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bubble.copyWith(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        status == null ? size : '$size · $status',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bubbleTime.copyWith(fontSize: 13, color: statusColor),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (view.busy) ...<Widget>[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              child: LinearProgressIndicator(
                minHeight: 4,
                // 0% (mới bắt đầu, hoặc chưa biết kích thước): vạch chạy qua lại.
                value: (progress?.fraction ?? 0) > 0 ? progress!.fraction : null,
                color: AppPalette.of(context).accent,
                backgroundColor: AppPalette.of(context).accent.withValues(alpha: 0.18),
              ),
            ),
          ],
          if (canSave && !saving && attachment.isPlayable && onPlay != null) ...<Widget>[
            const SizedBox(height: 8),
            _BubbleButton(
              key: Key('play-file-${message.messageId}'),
              icon: LucideIcons.play,
              label: attachment.mediaKind == MediaKind.video
                  ? l10n.mediaPlayVideo
                  : l10n.mediaPlayAudio,
              onPressed: onPlay,
            ),
          ],
          if (canSave && !saving) ...<Widget>[
            const SizedBox(height: 8),
            _BubbleButton(
              key: Key('save-file-${message.messageId}'),
              icon: LucideIcons.download,
              label: l10n.saveFileToPhone,
              onPressed: onSave,
            ),
          ],
          if (progress == null && issue == DirectTransferIssue.noDirectRoute) ...<Widget>[
            const SizedBox(height: 8),
            _BubbleButton(
              key: Key('no-route-why-${message.messageId}'),
              icon: LucideIcons.info,
              label: l10n.noRouteWhy,
              onPressed: () => showNoDirectRouteDialog(context),
            ),
          ],
          if (canApprove) ...<Widget>[
            const SizedBox(height: 8),
            _BubbleButton(
              key: Key('approve-direct-${message.messageId}'),
              icon: LucideIcons.arrowLeftRight,
              label: message.fromMe ? l10n.sendDirectlyAnyway : l10n.receiveDirectlyAnyway,
              onPressed: onApproveDirect,
            ),
          ],
          if (canRetry) ...<Widget>[
            const SizedBox(height: 8),
            _BubbleButton(
              key: Key('retry-download-${message.messageId}'),
              icon: LucideIcons.rotateCw,
              label: l10n.receiveAgain,
              onPressed: onRetryDownload,
            ),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// Ảnh xem trước trong bong bóng. Giải mã một lần khi [ready]; trong lúc
/// giải mã là một khung trống có vòng chờ; không xem trước được (không phải
/// ảnh, ảnh hỏng, quá lớn) thì không hiện gì, thẻ file vẫn như cũ.
class _ImagePreview extends StatefulWidget {
  const _ImagePreview({
    super.key,
    required this.messageId,
    required this.fileName,
    required this.ready,
    required this.load,
  });

  /// Ảnh cao quá mức này thì bị cắt bớt (xem đủ khi chạm vào).
  static const double maxHeight = 320;
  static const double placeholderHeight = 160;

  final String messageId;
  final String fileName;
  final bool ready;
  final Future<Uint8List?> Function() load;

  @override
  State<_ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<_ImagePreview> {
  Uint8List? _bytes;
  bool _loading = false;
  bool _gaveUp = false;

  @override
  void initState() {
    super.initState();
    _loadIfReady();
  }

  @override
  void didUpdateWidget(_ImagePreview old) {
    super.didUpdateWidget(old);
    // Vừa tải xong (hoặc tải lại sau khi Android dọn cache): thử lần nữa.
    if (widget.ready && !old.ready) _gaveUp = false;
    _loadIfReady();
  }

  Future<void> _loadIfReady() async {
    if (!widget.ready || _bytes != null || _loading || _gaveUp) return;
    _loading = true;
    Uint8List? bytes;
    try {
      bytes = await widget.load();
    } catch (_) {
      bytes = null;
    } finally {
      _loading = false;
    }
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _gaveUp = bytes == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) {
      if (!widget.ready || _gaveUp) return const SizedBox.shrink();
      return const Padding(padding: EdgeInsets.only(bottom: 8), child: _PreviewPlaceholder());
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        image: true,
        label: l10n.pictureTapToViewFullScreen(widget.fileName),
        excludeSemantics: true,
        child: GestureDetector(
          key: Key('image-preview-${widget.messageId}'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => ImageViewerPage(bytes: bytes, title: widget.fileName),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _ImagePreview.maxHeight),
              child: Image.memory(
                bytes,
                width: FileMessageContent.preferredWidth,
                fit: BoxFit.cover,
                // Giải mã ảnh ở đúng cỡ hiện trên màn hình: ít tốn RAM.
                cacheWidth: (FileMessageContent.preferredWidth * dpr).round(),
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, sync) =>
                    frame == null && !sync ? const _PreviewPlaceholder() : child,
                errorBuilder: (context, error, stack) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khung chờ trong lúc giải mã ảnh.
class _PreviewPlaceholder extends StatelessWidget {
  const _PreviewPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _ImagePreview.placeholderHeight,
      decoration: BoxDecoration(
        color: AppPalette.of(context).accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppPalette.of(context).accent),
      ),
    );
  }
}

/// Xem ảnh toàn màn hình, phóng to bằng hai ngón tay. Ảnh lấy từ RAM, không
/// lưu ra đâu cả; muốn giữ thì bấm "Lưu file về máy" trong bong bóng.
class ImageViewerPage extends StatelessWidget {
  const ImageViewerPage({super.key, required this.bytes, required this.title});

  final Uint8List bytes;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Center(
          child: InteractiveViewer(
            maxScale: 5,
            child: Image.memory(
              bytes,
              key: const Key('image-viewer'),
              gaplessPlayback: true,
              errorBuilder: (context, error, stack) =>
                  Text(l10n.cannotShowThisPicture, style: TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Biểu tượng theo loại file (MIME) của người gửi.
IconData fileIconFor(String mimeType) {
  final type = mimeType.toLowerCase();
  if (type.startsWith('image/')) return LucideIcons.fileImage;
  if (type.startsWith('video/')) return LucideIcons.fileVideo;
  if (type.startsWith('audio/')) return LucideIcons.fileMusic;
  if (type.contains('zip') ||
      type.contains('rar') ||
      type.contains('7z') ||
      type.contains('tar') ||
      type.contains('gzip')) {
    return LucideIcons.fileArchive;
  }
  if (type.contains('sheet') || type.contains('excel') || type.contains('csv')) {
    return LucideIcons.fileSpreadsheet;
  }
  if (type.contains('json') || type.contains('xml') || type.contains('javascript')) {
    return LucideIcons.fileCode;
  }
  if (type.startsWith('text/') ||
      type == 'application/pdf' ||
      type.contains('word') ||
      type.contains('opendocument.text')) {
    return LucideIcons.fileText;
  }
  return LucideIcons.file;
}

/// Trạng thái hiển thị của thẻ file, suy ra từ [FileState] và tiến độ.
class _FileView {
  const _FileView({
    this.status,
    this.busy = false,
    this.muted = false,
    this.danger = false,
    this.icon,
    this.approvable = false,
  });

  /// Dòng trạng thái sau kích thước ("Đang gửi thẳng 45%"); null = chỉ kích thước.
  final String? status;

  /// Đang mã hoá / tải / lưu: vòng và thanh tiến độ.
  final bool busy;

  /// File không dùng được nữa (hết hạn, hỏng, không hỗ trợ): biểu tượng xám.
  final bool muted;
  final bool danger;
  final IconData? icon;

  /// Đang chờ nối thẳng: hiện được nút "Vẫn gửi/nhận thẳng" khi Tor bật.
  final bool approvable;

  static String _percent(double fraction) => '${(fraction.clamp(0, 1) * 100).floor()}%';

  static _FileView of(ChatMessage message, FileProgress? progress, [DirectTransferIssue? issue]) {
    if (progress != null) {
      final f = progress.fraction;
      switch (progress.step) {
        case FileStep.encrypting:
          return _FileView(
            status: f > 0 ? l10n.encrypting(_percent(f)) : l10n.encrypting2,
            busy: true,
          );
        case FileStep.connecting:
          return _FileView(status: l10n.connectingDirectly, busy: true);
        case FileStep.uploading:
          return _FileView(status: l10n.sendingDirectly(_percent(f)), busy: true);
        case FileStep.downloading:
          return _FileView(status: l10n.receiving(_percent(f)), busy: true);
        case FileStep.verifying:
          return _FileView(status: l10n.checking, busy: true);
        case FileStep.saving:
          return _FileView(status: l10n.saving(_percent(f)), busy: true);
      }
    }
    final fromMe = message.fromMe;
    final state = message.fileState;
    // Đang chờ nối thẳng: vấn đề gần nhất (nếu có) thay cho câu chờ.
    final waitingDirect = fromMe
        ? state == FileState.uploaded
        : state == FileState.waiting || state == FileState.downloadFailed;
    if (waitingDirect && issue != null) {
      switch (issue) {
        case DirectTransferIssue.needsApprovalTor:
          return _FileView(
            status: fromMe ? l10n.torIsOnSendingDirectlyLets : l10n.torIsOnReceivingDirectlyLets,
            approvable: true,
          );
        case DirectTransferIssue.noDirectRoute:
          return _FileView(status: l10n.noDirectConnectionYetHahaWill);
        case DirectTransferIssue.interrupted:
          return _FileView(status: l10n.interruptedHahaWillContinueSending);
      }
    }
    switch (state) {
      case FileState.preparing:
        // Xếp hàng sau một file khác đang gửi.
        return _FileView(status: l10n.waitingToSend, busy: true);
      case FileState.uploadFailed:
        return _FileView(status: l10n.notSentYet, danger: true);
      case FileState.uploaded:
        return _FileView(status: l10n.waitingForTheReceiverToOpen);
      case FileState.transferred:
        return _FileView(status: l10n.deliveredToTheReceiverSPhone);
      case FileState.waiting:
        return _FileView(status: l10n.waitingForTheSenderSPhone);
      case FileState.downloadFailed:
        return _FileView(status: l10n.receivingFailed, danger: true);
      case FileState.notFriends:
        return _FileView(
          status: l10n.filesAreOnlyReceivedFromFriends,
          muted: true,
          icon: LucideIcons.userX,
        );
      case FileState.expired:
        return _FileView(status: l10n.theFileHasExpired, muted: true, icon: LucideIcons.timerOff);
      case FileState.corrupted:
        return _FileView(
          status: l10n.theFileIsDamagedOrWas,
          muted: true,
          danger: true,
          icon: LucideIcons.fileWarning,
        );
      case FileState.unsupported:
        return _FileView(
          status: l10n.hahaCannotOpenThisFile,
          muted: true,
          icon: LucideIcons.fileWarning,
        );
      case FileState.none:
      case FileState.downloaded:
        return const _FileView();
    }
  }
}

/// Hình tròn 44 px màu xanh có biểu tượng file; trong lúc truyền là vòng
/// tiến độ, có dấu X để huỷ khi [onCancel] khác null.
class _FileIcon extends StatelessWidget {
  const _FileIcon({
    required this.icon,
    required this.muted,
    required this.busy,
    required this.fraction,
    required this.onCancel,
  });

  static const double size = 44;

  final IconData icon;
  final bool muted;
  final bool busy;
  final double? fraction;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: muted ? p.textSecondary.withValues(alpha: 0.35) : AppPalette.of(context).accent,
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (busy)
            SizedBox(
              width: size - 6,
              height: size - 6,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                value: (fraction ?? 0) > 0 ? fraction : null,
                color: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
              ),
            ),
          Icon(
            busy && onCancel != null ? LucideIcons.x : icon,
            size: busy ? 18 : 22,
            color: Colors.white,
          ),
        ],
      ),
    );
    final cancel = onCancel;
    if (!busy || cancel == null) return circle;
    return Semantics(
      button: true,
      label: l10n.cancelSending,
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.cancelSending,
        child: GestureDetector(
          key: const Key('file-cancel-upload'),
          behavior: HitTestBehavior.opaque,
          onTap: cancel,
          child: circle,
        ),
      ),
    );
  }
}

/// Nút viên thuốc nhỏ trong bong bóng ("Lưu file về máy", "Nhận lại").
class _BubbleButton extends StatelessWidget {
  const _BubbleButton({super.key, required this.icon, required this.label, this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppPalette.of(context).accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppDimens.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            // 36 px trong Figma; cao hơn khi cỡ chữ lớn.
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 18, color: AppPalette.of(context).accent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.link.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.of(context).accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dòng hết hạn dưới tin nhắn file, ở cả hai bên: "Hết hạn lúc 09:57,
/// 01/11/2026" ("Đã hết hạn lúc ..." khi đã qua giờ đó).
class FileExpiryLine extends StatelessWidget {
  const FileExpiryLine({super.key, required this.expiresAt, this.now});

  final DateTime expiresAt;

  /// Giờ hiện tại (để kiểm thử); mặc định là lúc vẽ.
  final DateTime? now;

  static String textFor(DateTime expiresAt, DateTime now) {
    final when = TimeFormat.expiry(expiresAt);
    return expiresAt.isAfter(now) ? l10n.expiresAt(when) : l10n.expiredAt(when);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(LucideIcons.clock, size: 12, color: p.textSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              textFor(expiresAt, now ?? DateTime.now()),
              style: AppTextStyles.bubbleTime.copyWith(color: p.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bảng xác nhận trước khi gửi file: tên, kích thước, nơi lưu và nút "Gửi".
/// Trả về true khi người dùng bấm "Gửi".
Future<bool> showSendFileSheet(BuildContext context, PickedFile file) async {
  final result = await showRoundedSheet<bool>(context, (sheetContext) {
    final p = AppPalette.of(sheetContext);
    return SafeArea(
      top: false,
      // Cuộn được khi màn hình thấp (xoay ngang, chữ lớn).
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SheetHandle(),
            const SizedBox(height: 16),
            Text(
              l10n.sendFile,
              textAlign: TextAlign.center,
              style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                _FileIcon(
                  icon: fileIconFor(file.mimeType),
                  muted: false,
                  busy: false,
                  fraction: null,
                  onCancel: null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        file.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.rowTitle.copyWith(color: p.textPrimary),
                      ),
                      if (file.size >= 0) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          FileSizeFormat.format(file.size),
                          style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(LucideIcons.lock, size: 16, color: p.textSecondary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.theFileIsRenamedToThe,
                    style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              key: const Key('send-file-confirm'),
              label: l10n.send,
              icon: LucideIcons.send,
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
            const SizedBox(height: 4),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44)),
              onPressed: () => Navigator.of(sheetContext).pop(false),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  });
  return result ?? false;
}

/// Hộp thoại khi file người dùng chọn từ 500 MB trở lên.
Future<void> showFileTooLargeDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      insetPadding: dialogInsetPadding(context),
      title: Text(l10n.fileTooLarge2),
      content: Text(l10n.thisFileIsTooLargeTo),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close)),
      ],
    ),
  );
}

/// 26/11/2026: why a file (and later a call) cannot go straight between two
/// phones. Haha only connects directly (no TURN or other relay server that
/// would carry or keep the data), so when both networks block incoming
/// connections (symmetric NAT, carrier-grade NAT) it can only keep trying.
Future<void> showNoDirectRouteDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('no-route-dialog'),
      scrollable: true,
      title: Text(l10n.noRouteTitle),
      content: Text(l10n.noRouteBody),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close)),
      ],
    ),
  );
}
