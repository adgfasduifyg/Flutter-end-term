import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:video_player/video_player.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/file_models.dart';
import '../../l10n/l10n.dart';

/// 26/11/2026: plays a video or audio file of a chat. The encrypted blob is
/// decrypted into a temporary file in the app's private cache
/// ([FileTransferService.openMedia]); the copy is deleted when this page
/// closes (and at the next start, and by the panic wipe, if the app was
/// killed meanwhile). Android's ExoPlayer (package video_player) plays it.
class MediaPlayerPage extends StatefulWidget {
  const MediaPlayerPage({super.key, required this.args});

  final MediaPlayerArgs args;

  @override
  State<MediaPlayerPage> createState() => _MediaPlayerPageState();
}

class _MediaPlayerPageState extends State<MediaPlayerPage> {
  VideoPlayerController? _controller;
  String? _path;
  double _decrypted = 0;
  String? _error;
  bool _started = false;

  bool get _isVideo => widget.args.kind == MediaKind.video;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_open());
  }

  Future<void> _open() async {
    final files = AppScope.of(context).files;
    try {
      final path = await files.openMedia(
        widget.args.messageId,
        onProgress: (f) {
          if (mounted) setState(() => _decrypted = f);
        },
      );
      if (!mounted) {
        if (path != null) unawaited(files.closeMedia(path));
        return;
      }
      if (path == null) {
        setState(() => _error = l10n.mediaNotReady);
        return;
      }
      _path = path;
      final controller = VideoPlayerController.file(File(path));
      _controller = controller;
      await controller.initialize();
      controller.addListener(_onTick);
      if (!mounted) return;
      setState(() {});
      await controller.play();
    } catch (_) {
      if (mounted) setState(() => _error = l10n.mediaCannotPlay);
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    final controller = _controller;
    controller?.removeListener(_onTick);
    unawaited(controller?.dispose());
    final path = _path;
    if (path != null) unawaited(AppScope.of(context).files.closeMedia(path));
    super.dispose();
  }

  void _toggle() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      c.pause();
    } else {
      if (c.value.position >= c.value.duration) c.seekTo(Duration.zero);
      c.play();
    }
  }

  static String _time(Duration d) {
    String two(int v) => v.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final ready = c != null && c.value.isInitialized;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.args.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.rowTitle.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(child: Center(child: _body(c, ready))),
            if (ready) _controls(c),
          ],
        ),
      ),
    );
  }

  Widget _body(VideoPlayerController? c, bool ready) {
    final error = _error;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          error,
          key: const Key('media-error'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
        ),
      );
    }
    if (!ready) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(color: AppPalette.of(context).accent),
          const SizedBox(height: 16),
          Text(
            l10n.mediaPreparing((_decrypted * 100).round()),
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      );
    }
    if (_isVideo) {
      return GestureDetector(
        onTap: _toggle,
        child: AspectRatio(
          aspectRatio: c!.value.aspectRatio > 0 ? c.value.aspectRatio : 16 / 9,
          child: VideoPlayer(c),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppPalette.of(context).accent.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.music, size: 56, color: AppPalette.of(context).accent),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.args.fileName,
            textAlign: TextAlign.center,
            style: AppTextStyles.rowTitle.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _controls(VideoPlayerController c) {
    final v = c.value;
    final total = v.duration.inMilliseconds.toDouble();
    final at = v.position.inMilliseconds.clamp(0, v.duration.inMilliseconds).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
      child: Row(
        children: <Widget>[
          IconButton(
            key: const Key('media-play-pause'),
            tooltip: v.isPlaying ? l10n.mediaPause : l10n.mediaPlay,
            icon: Icon(
              v.isPlaying ? LucideIcons.pause : LucideIcons.play,
              color: Colors.white,
              size: 30,
            ),
            onPressed: _toggle,
          ),
          Text(_time(v.position), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Expanded(
            child: Slider(
              key: const Key('media-seek'),
              value: total <= 0 ? 0 : at,
              max: total <= 0 ? 1 : total,
              activeColor: AppPalette.of(context).accent,
              onChanged: total <= 0
                  ? null
                  : (value) => c.seekTo(Duration(milliseconds: value.round())),
            ),
          ),
          Text(_time(v.duration), style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Opens the player for a playable file message.
Future<void> openMediaPlayer(BuildContext context, String messageId, FileAttachment file) {
  return Navigator.of(context).pushNamed(
    AppRoutes.mediaPlayer,
    arguments: MediaPlayerArgs(messageId: messageId, fileName: file.fileName, kind: file.mediaKind),
  );
}
