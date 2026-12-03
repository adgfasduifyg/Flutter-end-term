import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Light blue circle with a blue line icon, used on onboarding screens.
class IconCircle extends StatelessWidget {
  const IconCircle({
    super.key,
    required this.icon,
    this.size = AppDimens.onboardingIconCircle,
    this.iconSize = 52,
    this.badge,
  });

  final IconData icon;
  final double size;
  final double iconSize;

  /// Small blue badge icon at the bottom right (e.g. mobile data on step 1).
  final IconData? badge;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        children: <Widget>[
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.iconCircle, shape: BoxShape.circle),
            child: Icon(icon, size: iconSize, color: AppPalette.of(context).accent),
          ),
          if (badge != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppPalette.of(context).accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.background, width: 3),
                ),
                child: Icon(badge, size: 16, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

/// Page indicator: active dot is a 20x6 pill, others 6x6 dots.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? AppPalette.of(context).accent : p.handle,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
