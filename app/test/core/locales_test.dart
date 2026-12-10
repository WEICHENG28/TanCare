import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/locales.dart';

void main() {
  group('resolveAppLocale', () {
    Locale resolve(List<Locale>? locales) =>
        resolveAppLocale(locales, supportedAppLocales);

    test('defaults to zh-TW when no locale is given', () {
      expect(resolve(null), const Locale('zh', 'TW'));
      expect(resolve(const []), const Locale('zh', 'TW'));
    });

    test('maps every Chinese locale to zh-TW', () {
      expect(resolve(const [Locale('zh', 'TW')]), const Locale('zh', 'TW'));
      expect(resolve(const [Locale('zh', 'HK')]), const Locale('zh', 'TW'));
      expect(resolve(const [Locale('zh')]), const Locale('zh', 'TW'));
    });

    test('uses English for English devices', () {
      expect(resolve(const [Locale('en', 'US')]), const Locale('en'));
    });

    test('respects the order of preferred languages', () {
      expect(
        resolve(const [Locale('ja'), Locale('en'), Locale('zh', 'TW')]),
        const Locale('en'),
      );
    });

    test('falls back to zh-TW for unsupported languages', () {
      expect(
        resolve(const [Locale('ja'), Locale('fr')]),
        const Locale('zh', 'TW'),
      );
    });
  });
}
