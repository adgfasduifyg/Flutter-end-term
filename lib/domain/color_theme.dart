import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show HSLColor;

/// Module 10 (27/11/2026): the app's colour theme, chosen in Cài đặt >
/// Giao diện > Màu giao diện. Either one solid colour or a gradient of two
/// or three colours in one of four directions. The light / dark choice
/// stays separate; this only changes the main colour (buttons, links,
/// switches, outgoing bubbles, the chat background tint).
///
/// Saved as a short text in `AppSettings.colorTheme` ([encode]); the
/// default Haha blue is saved as null.
enum ColorThemeKind { solid, gradient }

/// Direction of a gradient, from its first colour to its last.
enum GradientDirection {
  /// Top left to bottom right.
  diagonal,

  /// Left to right.
  horizontal,

  /// Top to bottom.
  vertical,

  /// Bottom left to top right.
  diagonalUp,
}

@immutable
class ColorTheme {
  /// One colour everywhere.
  ColorTheme.solid(Color color)
    : kind = ColorThemeKind.solid,
      colors = List<Color>.unmodifiable(<Color>[_opaque(color)]),
      direction = GradientDirection.diagonal;

  /// Two or three colours, first to last in [direction].
  ColorTheme.gradient(List<Color> colors, {this.direction = GradientDirection.diagonal})
    : kind = ColorThemeKind.gradient,
      colors = List<Color>.unmodifiable(colors.map(_opaque)) {
    if (colors.length < minGradientColors || colors.length > maxGradientColors) {
      throw ArgumentError.value(colors.length, 'colors', 'a gradient has 2 or 3 colors');
    }
  }

  static const int minGradientColors = 2;
  static const int maxGradientColors = 3;

  /// The Haha blue of the Figma file (`AppColors` before module 10).
  static const Color hahaBlue = Color(0xFF2AABEE);

  /// The default theme.
  static final ColorTheme haha = ColorTheme.solid(hahaBlue);

  final ColorThemeKind kind;

  /// One colour for [ColorThemeKind.solid], 2-3 for a gradient. Opaque.
  final List<Color> colors;

  /// Only used by gradients.
  final GradientDirection direction;

  bool get isGradient => kind == ColorThemeKind.gradient;

  bool get isDefault => this == haha;

  /// Links, icons, switches and text in the theme colour: the solid colour,
  /// or the first colour of a gradient.
  Color get accent => colors.first;

  ColorTheme withDirection(GradientDirection d) =>
      isGradient ? ColorTheme.gradient(colors, direction: d) : this;

  // ---------------------------------------------------------------------------
  // Presets

  /// Solid colours offered in the picker (the first is Haha blue).
  static final List<ColorTheme> solidPresets = <ColorTheme>[
    for (final c in const <Color>[
      hahaBlue,
      Color(0xFF007AFF), // blue
      Color(0xFF5856D6), // indigo
      Color(0xFFAF52DE), // purple
      Color(0xFFE0457B), // pink
      Color(0xFFE53935), // red
      Color(0xFFF57C00), // orange
      Color(0xFF2E9E4F), // green
      Color(0xFF00897B), // teal
      Color(0xFF546E7A), // slate
    ])
      ColorTheme.solid(c),
  ];

  /// Gradients offered in the picker.
  static final List<ColorTheme> gradientPresets = <ColorTheme>[
    ColorTheme.gradient(const <Color>[hahaBlue, Color(0xFF1E6FD4)]), // Haha logo
    ColorTheme.gradient(const <Color>[Color(0xFF8E2DE2), Color(0xFF4A00E0)]), // violet
    ColorTheme.gradient(const <Color>[Color(0xFFE0457B), Color(0xFFF57C00)]), // sunset
    ColorTheme.gradient(const <Color>[Color(0xFF11998E), Color(0xFF2E9E4F)]), // forest
    ColorTheme.gradient(const <Color>[Color(0xFFE53935), Color(0xFF8E24AA)]), // berry
    ColorTheme.gradient(const <Color>[
      Color(0xFF0072FF),
      Color(0xFF7B1FA2),
      Color(0xFFE0457B),
    ]), // aurora
    ColorTheme.gradient(const <Color>[Color(0xFF1E6FD4), Color(0xFF00897B)]), // ocean
    ColorTheme.gradient(const <Color>[Color(0xFF434343), Color(0xFF1C6EA4)]), // night
  ];

  // ---------------------------------------------------------------------------
  // Readability

  /// Highest relative luminance kept: white text on the colour stays
  /// readable (Haha blue is 0.36).
  static const double maxLuminance = 0.40;

  /// Lowest relative luminance kept: the colour still shows on the black
  /// (AMOLED) dark theme.
  static const double minLuminance = 0.03;

  /// [color] made opaque and, when it is too light for white text or too
  /// dark for the black theme, its lightness moved (hue and saturation
  /// stay) until it fits.
  static Color readable(Color color) {
    var c = _opaque(color);
    final lum = c.computeLuminance();
    if (lum >= minLuminance && lum <= maxLuminance) return c;
    final hsl = HSLColor.fromColor(c);
    final darker = lum > maxLuminance;
    // Lightness is monotonic in luminance for a fixed hue and saturation.
    var lo = darker ? 0.0 : hsl.lightness;
    var hi = darker ? hsl.lightness : 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      final l = hsl.withLightness(mid).toColor().computeLuminance();
      if (darker) {
        if (l > maxLuminance) {
          hi = mid;
        } else {
          lo = mid;
        }
      } else {
        if (l < minLuminance) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
    }
    c = hsl.withLightness(darker ? lo : hi).toColor();
    return c;
  }

  static bool isReadable(Color color) {
    final lum = _opaque(color).computeLuminance();
    return lum >= minLuminance - 1e-6 && lum <= maxLuminance + 1e-6;
  }

  /// The same theme with every colour made [readable].
  ColorTheme toReadable() => isGradient
      ? ColorTheme.gradient(colors.map(readable).toList(), direction: direction)
      : ColorTheme.solid(readable(colors.single));

  // ---------------------------------------------------------------------------
  // Text form

  /// `solid:2aabee` or `gradient:diagonal:2aabee,1e6fd4`.
  String encode() {
    final hex = colors.map(hexOf).join(',');
    return isGradient ? 'gradient:${direction.name}:$hex' : 'solid:$hex';
  }

  /// Reads [encode]'s text; anything unreadable (or null) gives [haha].
  /// Colours are made [readable], so a hand-edited value cannot make the
  /// UI unreadable.
  static ColorTheme decode(String? text) {
    if (text == null) return haha;
    final parts = text.trim().split(':');
    try {
      if (parts.length == 2 && parts[0] == 'solid') {
        final c = parseHex(parts[1]);
        if (c != null) return ColorTheme.solid(readable(c));
      } else if (parts.length == 3 && parts[0] == 'gradient') {
        final direction = GradientDirection.values.where((d) => d.name == parts[1]).firstOrNull;
        final colors = parts[2].split(',').map(parseHex).toList();
        if (direction != null &&
            colors.length >= minGradientColors &&
            colors.length <= maxGradientColors &&
            colors.every((c) => c != null)) {
          return ColorTheme.gradient(
            colors.map((c) => readable(c!)).toList(),
            direction: direction,
          );
        }
      }
    } on ArgumentError {
      // Falls through to the default.
    }
    return haha;
  }

  /// `2aabee` (6 lowercase hex digits, no alpha).
  static String hexOf(Color c) => (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');

  /// 6 hex digits, with or without `#`; null otherwise.
  static Color? parseHex(String text) {
    var t = text.trim();
    if (t.startsWith('#')) t = t.substring(1);
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(t)) return null;
    return Color(0xFF000000 | int.parse(t, radix: 16));
  }

  static Color _opaque(Color c) => Color(0xFF000000 | (c.toARGB32() & 0xFFFFFF));

  @override
  bool operator ==(Object other) =>
      other is ColorTheme &&
      other.kind == kind &&
      (kind == ColorThemeKind.solid || other.direction == direction) &&
      listEquals(
        other.colors.map((c) => c.toARGB32()).toList(),
        colors.map((c) => c.toARGB32()).toList(),
      );

  @override
  int get hashCode => Object.hash(
    kind,
    kind == ColorThemeKind.solid ? null : direction,
    Object.hashAll(colors.map((c) => c.toARGB32())),
  );

  @override
  String toString() => 'ColorTheme(${encode()})';
}
