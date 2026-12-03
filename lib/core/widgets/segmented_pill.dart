import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// Pill segmented control of frames 20-23 ("Giới thiệu" / "Cài đặt" and the
/// theme choice) and 18-19 ("Mã của tôi" / "Quét mã"). The track is 43 px
/// high with a 35 px white thumb; the tap areas also cover [hitPadding]
/// around the track so they reach 44 px.
class SegmentedPill extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    required this.trackColor,
    this.hitPadding = EdgeInsets.zero,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final Color trackColor;
  final EdgeInsets hitPadding;

  static const double _trackHeight = 43;

  /// Space between the track edge and the thumbs, and between two thumbs.
  static const double _inset = 4;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final n = labels.length;
    final hp = hitPadding;
    return SizedBox(
      height: _trackHeight + hp.vertical,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumbWidth =
              (constraints.maxWidth - hp.horizontal - 2 * _inset - (n - 1) * _inset) / n;
          return Stack(
            children: <Widget>[
              Positioned(
                left: hp.left,
                top: hp.top,
                right: hp.right,
                bottom: hp.bottom,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(AppDimens.radius),
                  ),
                ),
              ),
              // Each tap area reaches the middle of the gaps and the outer
              // edges, so the whole control (with hitPadding) is tappable.
              Row(
                children: <Widget>[
                  for (var i = 0; i < n; i++)
                    _segment(
                      p,
                      i,
                      EdgeInsets.fromLTRB(
                        i == 0 ? hp.left + _inset : _inset / 2,
                        hp.top + _inset,
                        i == n - 1 ? hp.right + _inset : _inset / 2,
                        hp.bottom + _inset,
                      ),
                      thumbWidth,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _segment(AppPalette p, int i, EdgeInsets padding, double thumbWidth) {
    final on = i == selected;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Padding(
          padding: padding,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: thumbWidth,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? p.segmentSelected : p.segmentSelected.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(AppDimens.radius),
            ),
            child: Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.segment.copyWith(
                fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                color: on ? p.textPrimary : p.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
