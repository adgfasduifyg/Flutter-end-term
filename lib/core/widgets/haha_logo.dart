import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The Haha logo: blue gradient circle with a white chat bubble and an "h".
///
/// Tapping it 3 times within 1.5 seconds calls [onTripleTap] (the hidden
/// panic wipe). There is deliberately no visual hint for this gesture.
/// A single tap calls [onTap] after the triple-tap window has passed.
class HahaLogo extends StatefulWidget {
  const HahaLogo({super.key, this.size = 140, this.tail = true, this.onTripleTap, this.onTap});

  final double size;

  /// Speech-bubble tail under the glyph. The About and Settings header in
  /// Figma (frames 20-23) draws a plain rounded rectangle instead.
  final bool tail;
  final VoidCallback? onTripleTap;
  final VoidCallback? onTap;

  @override
  State<HahaLogo> createState() => _HahaLogoState();
}

class _HahaLogoState extends State<HahaLogo> {
  static const Duration _window = Duration(milliseconds: 1500);
  static const double _minTapSize = 44;
  final List<DateTime> _taps = <DateTime>[];
  bool _singleTapScheduled = false;

  void _handleTap() {
    final now = DateTime.now();
    _taps.add(now);
    _taps.removeWhere((t) => now.difference(t) > _window);
    if (_taps.length >= 3) {
      _taps.clear();
      widget.onTripleTap?.call();
      return;
    }
    if (widget.onTap == null) return;
    if (widget.onTripleTap == null) {
      widget.onTap!();
      return;
    }
    // Wait a little so a triple tap does not first open another screen.
    if (_singleTapScheduled) return;
    _singleTapScheduled = true;
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      _singleTapScheduled = false;
      if (!mounted || _taps.length != 1) return;
      // A single tap is used up here: coming straight back and tapping twice
      // must not count it as the first tap of a triple tap (the wipe).
      _taps.clear();
      // Another page opened meanwhile (the user went on): do not open this
      // one on top of it.
      if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
      widget.onTap!();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final logo = SizedBox(
      width: s,
      height: s,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.logoGradientTop, AppColors.logoGradientBottom],
          ),
        ),
        child: Center(child: _Bubble(size: s, tail: widget.tail)),
      ),
    );
    if (widget.onTripleTap == null && widget.onTap == null) return logo;
    // Small logos (app bars) still get a 44 px tap target.
    final box = s < _minTapSize ? _minTapSize : s;
    return Semantics(
      button: widget.onTap != null,
      label: 'Haha',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: SizedBox(width: box, height: box, child: Center(child: logo)),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.tail});

  final double size;
  final bool tail;

  @override
  Widget build(BuildContext context) {
    final w = size * 0.5;
    final h = size * 0.4;
    if (!tail) {
      return Container(
        width: w,
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.17),
        ),
        child: _glyph(),
      );
    }
    final tailSize = size * 0.085;
    return SizedBox(
      width: w,
      height: h + tailSize * 0.5,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: w * 0.2,
            top: h - tailSize * 0.7,
            child: Transform.rotate(
              angle: 0.785398, // 45 degrees
              child: Container(
                width: tailSize,
                height: tailSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(tailSize * 0.25),
                ),
              ),
            ),
          ),
          Container(
            width: w,
            height: h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(h / 2),
            ),
            child: _glyph(),
          ),
        ],
      ),
    );
  }

  Widget _glyph() => Text(
        'h',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: size * 0.243,
          height: 1.0,
          color: AppColors.logoGlyph,
        ),
      );
}
