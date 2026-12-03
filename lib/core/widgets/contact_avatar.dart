import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/display_name.dart';

/// Round avatar with the first letter of the name on a color picked from the
/// public key (same color for the same person everywhere).
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.publicKeyHex,
    required this.name,
    this.size = 52,
    this.icon,
  });

  final String publicKeyHex;
  final String name;
  final double size;

  /// Shows an icon instead of the initial (e.g. the account avatar).
  final IconData? icon;

  static Color colorFor(String publicKeyHex) {
    if (publicKeyHex.isEmpty) return AppColors.accent;
    final head = publicKeyHex.length >= 6 ? publicKeyHex.substring(0, 6) : publicKeyHex;
    final v = int.tryParse(head, radix: 16) ?? 0;
    return AppColors.avatarPalette[v % AppColors.avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colorFor(publicKeyHex), shape: BoxShape.circle),
      child: icon != null
          ? Icon(icon, color: Colors.white, size: size * 0.46)
          : Text(
              avatarInitial(name),
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: size * 0.42,
                color: Colors.white,
                height: 1.0,
              ),
            ),
    );
  }
}
