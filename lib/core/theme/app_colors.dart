import 'package:flutter/material.dart';

import '../../domain/color_theme.dart';

/// Colors taken from the Haha Figma file (light row and AMOLED dark row).
///
/// Use [AppPalette.of] in widgets so light and dark mode both work:
/// `final c = AppPalette.of(context); Container(color: c.card)`.
class AppColors {
  AppColors._();

  // Brand

  static ColorTheme _theme = ColorTheme.haha;

  /// Module 10: the colour theme in use. Set by `HahaApp` from the settings
  /// (then every element is rebuilt once, like a language change).
  static ColorTheme get theme => _theme;

  /// The theme colour (Haha blue by default): links, icons, switches,
  /// buttons. For a gradient theme, its first colour.
  static Color get accent => _theme.accent;

  /// Buttons and the new-chat button: the theme's gradient, or null for a
  /// solid theme (then they use [accent]).
  static Gradient? get accentGradient =>
      _theme.isGradient ? themeGradient(_theme.colors, _theme.direction) : null;

  static const Color logoGradientTop = Color(0xFF37BBFE);
  static const Color logoGradientBottom = Color(0xFF1E96D4);
  static const Color logoGlyph = Color(0xFF229ED9);

  // Status
  static const Color danger = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color successSurface = Color(0xFFE3F6EA);
  static const Color warning = Color(0xFFFF9500);
  static const Color star = Color(0xFFFFC107);

  /// Avatar backgrounds, picked from the public key so a contact keeps its color.
  static const List<Color> avatarPalette = <Color>[
    Color(0xFF2AABEE),
    Color(0xFFFF9500),
    Color(0xFF5856D6),
    Color(0xFFAF52DE),
    Color(0xFF34C759),
    Color(0xFFFF885E),
  ];

  static const Color secondaryText = Color(0xFF8E8E93);
}

/// Module 10: sets [AppColors.theme]. Returns whether it changed.
bool setAppColorTheme(ColorTheme theme) {
  if (AppColors._theme == theme) return false;
  AppColors._theme = theme;
  return true;
}

/// A linear gradient of [colors] in [direction].
LinearGradient themeGradient(List<Color> colors, GradientDirection direction) {
  final (begin, end) = switch (direction) {
    GradientDirection.diagonal => (Alignment.topLeft, Alignment.bottomRight),
    GradientDirection.horizontal => (Alignment.centerLeft, Alignment.centerRight),
    GradientDirection.vertical => (Alignment.topCenter, Alignment.bottomCenter),
    GradientDirection.diagonalUp => (Alignment.bottomLeft, Alignment.topRight),
  };
  return LinearGradient(begin: begin, end: end, colors: colors);
}

/// Theme-dependent colors. Registered as a [ThemeExtension] in `app_theme.dart`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.groupedBackground,
    required this.chatBackground,
    required this.card,
    required this.field,
    required this.segmented,
    required this.segmentSelected,
    required this.divider,
    required this.handle,
    required this.sheet,
    required this.iconCircle,
    required this.bubbleIn,
    required this.bubbleOut,
    required this.bubbleOutTime,
    required this.textPrimary,
    required this.textSecondary,
    required this.scrim,
    this.accent = ColorTheme.hahaBlue,
    this.accentGradient,
    this.bubbleOutGradient,
    this.chatGradient,
  });

  /// Plain screens: startup, permissions, chat list.
  final Color background;

  /// iOS-style grouped screens: account, settings, new chat, profile sheet.
  final Color groupedBackground;

  /// Behind message bubbles.
  final Color chatBackground;
  final Color card;

  /// Search box, message input, explanation cards on white screens.
  final Color field;
  final Color segmented;
  final Color segmentSelected;
  final Color divider;
  final Color handle;
  final Color sheet;

  /// Light blue circle behind onboarding icons and the account button.
  final Color iconCircle;
  final Color bubbleIn;
  final Color bubbleOut;
  final Color bubbleOutTime;
  final Color textPrimary;
  final Color textSecondary;
  final Color scrim;

  /// Module 10: the theme colour, read through the theme so widgets that
  /// use it rebuild when it changes (prefer this to [AppColors.accent]).
  final Color accent;

  /// Module 10: the theme gradient for buttons (null for a solid theme).
  final Gradient? accentGradient;

  /// Module 10, gradient themes: outgoing bubbles and the chat background
  /// (null for solid themes, which use [bubbleOut] and [chatBackground]).
  final Gradient? bubbleOutGradient;
  final Gradient? chatGradient;

  static const AppPalette light = AppPalette(
    background: Color(0xFFFFFFFF),
    groupedBackground: Color(0xFFF2F2F7),
    chatBackground: Color(0xFFEEF3F7),
    card: Color(0xFFFFFFFF),
    field: Color(0xFFF4F4F5),
    segmented: Color(0xFFE3E3E8),
    segmentSelected: Color(0xFFFFFFFF),
    divider: Color(0xFFE5E5EA),
    handle: Color(0xFFD1D1D6),
    sheet: Color(0xFFF2F2F7),
    iconCircle: Color(0xFFE8F5FD),
    bubbleIn: Color(0xFFFFFFFF),
    bubbleOut: Color(0xFFD7EFFD),
    bubbleOutTime: Color(0xFF4FA3D1),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF8E8E93),
    scrim: Color(0x66000000),
  );

  /// AMOLED dark: pure black background (#000000) as decided in the design.
  static const AppPalette dark = AppPalette(
    background: Color(0xFF000000),
    groupedBackground: Color(0xFF000000),
    chatBackground: Color(0xFF000000),
    card: Color(0xFF1C1C1E),
    field: Color(0xFF1C1C1E),
    segmented: Color(0xFF1C1C1E),
    segmentSelected: Color(0xFF3A3A3C),
    divider: Color(0xFF39393D),
    handle: Color(0xFF48484A),
    sheet: Color(0xFF121214),
    iconCircle: Color(0xFF0A2533),
    bubbleIn: Color(0xFF1C1C1E),
    bubbleOut: Color(0xFF1D5B7D),
    bubbleOutTime: Color(0xFF9FD3F0),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF8E8E93),
    scrim: Color(0x99000000),
  );

  /// Module 10: this palette with the theme-coloured parts (icon circles,
  /// outgoing bubbles and their time, the chat background) made from
  /// [theme]. The default theme gives the Figma colours unchanged.
  AppPalette themed(ColorTheme theme, Brightness brightness) {
    if (theme.isDefault) return this;
    final dark = brightness == Brightness.dark;
    Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    Color circle(Color c) => dark ? mix(black, c, 0.21) : mix(white, c, 0.11);
    Color bubble(Color c) => dark ? mix(black, c, 0.53) : mix(white, c, 0.19);
    Color time(Color c) => dark ? mix(c, white, 0.5) : mix(c, const Color(0xFF808080), 0.3);
    Color chat(Color c) => dark ? chatBackground : mix(const Color(0xFFF3F3F5), c, 0.05);
    final c = theme.accent;
    final gradient = theme.isGradient;
    // The time and ticks sit over the whole bubble: for a gradient, take
    // them from its middle colour.
    final middle = gradient ? Color.lerp(theme.colors.first, theme.colors.last, 0.5)! : c;
    return AppPalette(
      background: background,
      groupedBackground: groupedBackground,
      chatBackground: chat(c),
      card: card,
      field: field,
      segmented: segmented,
      segmentSelected: segmentSelected,
      divider: divider,
      handle: handle,
      sheet: sheet,
      iconCircle: circle(c),
      bubbleIn: bubbleIn,
      bubbleOut: bubble(c),
      bubbleOutTime: time(middle),
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      scrim: scrim,
      accent: theme.accent,
      accentGradient: gradient ? themeGradient(theme.colors, theme.direction) : null,
      bubbleOutGradient: gradient
          ? themeGradient(theme.colors.map(bubble).toList(), theme.direction)
          : null,
      chatGradient: gradient && !dark
          ? themeGradient(theme.colors.map(chat).toList(), theme.direction)
          : null,
    );
  }

  static AppPalette of(BuildContext context) => Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      groupedBackground: l(groupedBackground, other.groupedBackground),
      chatBackground: l(chatBackground, other.chatBackground),
      card: l(card, other.card),
      field: l(field, other.field),
      segmented: l(segmented, other.segmented),
      segmentSelected: l(segmentSelected, other.segmentSelected),
      divider: l(divider, other.divider),
      handle: l(handle, other.handle),
      sheet: l(sheet, other.sheet),
      iconCircle: l(iconCircle, other.iconCircle),
      bubbleIn: l(bubbleIn, other.bubbleIn),
      bubbleOut: l(bubbleOut, other.bubbleOut),
      bubbleOutTime: l(bubbleOutTime, other.bubbleOutTime),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      scrim: l(scrim, other.scrim),
      accent: l(accent, other.accent),
      accentGradient: Gradient.lerp(accentGradient, other.accentGradient, t),
      bubbleOutGradient: Gradient.lerp(bubbleOutGradient, other.bubbleOutGradient, t),
      chatGradient: Gradient.lerp(chatGradient, other.chatGradient, t),
    );
  }
}
