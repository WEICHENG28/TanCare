import 'dart:ui';

/// Locales the app ships with. The first entry is the default (zh-TW).
const List<Locale> supportedAppLocales = [Locale('zh', 'TW'), Locale('en')];

/// Picks the app locale for the device's preferred [locales].
///
/// Traditional Chinese (zh-TW) is the default: any Chinese locale and any
/// unsupported language fall back to it. English is used only when the user
/// prefers English over every other supported language.
Locale resolveAppLocale(List<Locale>? locales, Iterable<Locale> supported) {
  for (final locale in locales ?? const <Locale>[]) {
    if (locale.languageCode == 'zh') return supportedAppLocales.first;
    if (locale.languageCode == 'en') return const Locale('en');
  }
  return supportedAppLocales.first;
}
