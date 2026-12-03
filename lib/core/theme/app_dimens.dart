/// Sizes from the Figma file.
///
/// Corner radius rule of the design: 40 everywhere. Elements shorter than 80 px
/// therefore become pills (Flutter clamps a radius larger than half the height),
/// and circles stay fully round. So `BorderRadius.circular(AppDimens.radius)`
/// is right for cards, buttons, bubbles, fields and sheets alike.
class AppDimens {
  AppDimens._();

  static const double radius = 40;

  /// Horizontal page padding used by cards and buttons.
  static const double pagePadding = 16;

  /// Onboarding screens use a wider side padding.
  static const double onboardingPadding = 32;

  static const double buttonHeight = 52;
  static const double searchHeight = 39;
  static const double fabSize = 58;
  static const double chatListAvatar = 52;
  static const double headerAvatar = 40;
  static const double rowAvatar = 44;
  static const double profileAvatar = 96;
  static const double onboardingIconCircle = 112;
  static const double logoHero = 140;
  static const double appBarLogo = 36;
}
