import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';

/// Module 4: round avatar of a group (blue, people icon) or a channel
/// (purple, megaphone), as in frames 08, 12, 14, 25 and 26.
class RoomAvatar extends StatelessWidget {
  const RoomAvatar({super.key, required this.isChannel, this.size = 52, this.purple = false});

  final bool isChannel;
  final double size;

  /// Purple even for a group (the large icon of frames 12 and 13 is purple
  /// in Figma for the key screen).
  final bool purple;

  static const Color channelColor = Color(0xFFAF52DE);

  @override
  Widget build(BuildContext context) {
    final color = isChannel || purple ? channelColor : AppPalette.of(context).accent;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(
        isChannel ? LucideIcons.megaphone : LucideIcons.users,
        color: Colors.white,
        size: size * 0.46,
      ),
    );
  }
}
