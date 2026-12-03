import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// UI language (flutter gen-l10n). Texts live in `app_vi.arb` (template,
/// the app's native language) and `app_en.arb`; `flutter gen-l10n` (run by
/// `flutter pub get` / `flutter run`, `generate: true` in pubspec.yaml)
/// builds `gen/app_localizations*.dart`.
///
/// Screens and services read texts through [l10n], the strings of the
/// language in use, so texts built outside a widget (engine errors,
/// notifications, system lines of groups) follow the language too.
/// [HahaApp] calls [setAppLocale] whenever the language setting changes.
class AppLanguage {
  AppLanguage._();

  /// Vietnamese is the default (and the language of the tests).
  static const Locale fallback = Locale('vi');

  static const List<Locale> supported = <Locale>[Locale('vi'), Locale('en')];

  /// The stored setting: 'vi' or 'en'. The app does not follow the
  /// phone's language (user decision of 26/11/2026).
  static const String vietnamese = 'vi';
  static const String english = 'en';

  /// The locale for the stored [setting] ('vi', 'en' or null): English only
  /// when chosen, else Vietnamese.
  static Locale resolve(String? setting) =>
      setting == english ? const Locale('en') : fallback;
}

AppLocalizations _current = lookupAppLocalizations(AppLanguage.fallback);

/// Texts in the language in use.
AppLocalizations get l10n => _current;

/// The language in use now (`vi` or `en`).
Locale get currentAppLocale => Locale(_current.localeName);

/// Switches every text read through [l10n] to [locale].
void setAppLocale(Locale locale) {
  final supported = AppLanguage.supported.any((l) => l.languageCode == locale.languageCode);
  _current = lookupAppLocalizations(supported ? Locale(locale.languageCode) : AppLanguage.fallback);
}
