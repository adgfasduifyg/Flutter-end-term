import 'package:flutter/material.dart';

/// Text styles measured in the Figma file (font Inter). Colors are left out on
/// purpose: apply `AppPalette.of(context).textPrimary` / `textSecondary` or
/// `AppColors.accent` with `.copyWith(color: ...)`.
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Inter';

  /// "Haha" on the startup and about screens: 28 Bold.
  static const TextStyle brandTitle =
      TextStyle(fontFamily: fontFamily, fontSize: 28, fontWeight: FontWeight.w700);

  /// Onboarding titles ("Wi-Fi và mạng di động"): 24 Bold, line height 30.
  static const TextStyle onboardingTitle = TextStyle(
      fontFamily: fontFamily, fontSize: 24, fontWeight: FontWeight.w700, height: 30 / 24);

  /// Onboarding body text: 16 Regular, line height 23, secondary color.
  static const TextStyle onboardingBody = TextStyle(
      fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w400, height: 23 / 16);

  /// Large titles in the app bar of the chat list ("Đoạn chat"): 20 SemiBold.
  static const TextStyle largeTitle =
      TextStyle(fontFamily: fontFamily, fontSize: 20, fontWeight: FontWeight.w600);

  /// Page titles and chat header name ("Tài khoản", "Claire Martin"): 17 SemiBold.
  static const TextStyle pageTitle =
      TextStyle(fontFamily: fontFamily, fontSize: 17, fontWeight: FontWeight.w600);

  /// Profile name ("@anon1630"): 22 SemiBold.
  static const TextStyle profileName =
      TextStyle(fontFamily: fontFamily, fontSize: 22, fontWeight: FontWeight.w600);

  /// Chat list name: 16 SemiBold.
  static const TextStyle chatName =
      TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w600);

  /// Chat list preview: 15 Regular, secondary.
  static const TextStyle chatPreview =
      TextStyle(fontFamily: fontFamily, fontSize: 15, fontWeight: FontWeight.w400);

  /// Times in the chat list ("09:46", "Hôm qua"): 13 Regular.
  static const TextStyle listTime =
      TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w400);

  /// Unread badge number: 13 SemiBold white.
  static const TextStyle badge = TextStyle(
      fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white);

  /// Message bubble text: 15 Regular, line height 20.
  static const TextStyle bubble = TextStyle(
      fontFamily: fontFamily, fontSize: 15, fontWeight: FontWeight.w400, height: 20 / 15);

  /// Time inside a bubble: 11 Regular.
  static const TextStyle bubbleTime =
      TextStyle(fontFamily: fontFamily, fontSize: 11, fontWeight: FontWeight.w400);

  /// Section headers ("BIỆT DANH", "GIAO DIỆN"): 13 SemiBold uppercase, secondary.
  static const TextStyle sectionHeader = TextStyle(
      fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2);

  /// Row titles in cards and sheets ("Chạy nền", "Tin nhắn mới"): 16 Medium.
  static const TextStyle rowTitle =
      TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w500);

  /// Row subtitles: 13 Regular, line height 18, secondary.
  static const TextStyle rowSubtitle = TextStyle(
      fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w400, height: 18 / 13);

  /// Plain field values ("anon1630", npub): 16 Regular.
  static const TextStyle fieldValue =
      TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w400);

  /// Explanation card rows on permission screens: 15 Regular, line height 21.
  static const TextStyle explanation = TextStyle(
      fontFamily: fontFamily, fontSize: 15, fontWeight: FontWeight.w400, height: 21 / 15);

  /// Primary button label: 16 SemiBold white.
  static const TextStyle button = TextStyle(
      fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white);

  /// Text links ("Để sau", "Xem hướng dẫn..."): 15 Medium accent.
  static const TextStyle link =
      TextStyle(fontFamily: fontFamily, fontSize: 15, fontWeight: FontWeight.w500);

  /// Step label ("Bước 1/3"): 14 Medium secondary.
  static const TextStyle stepLabel =
      TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w500);

  /// Small secondary text (npub under a name, captions): 14 Regular.
  static const TextStyle caption =
      TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w400);

  /// Segmented control label: 14 SemiBold when selected, 14 Medium otherwise.
  static const TextStyle segment =
      TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w600);
}
