import 'dart:ui';

import 'package:flatzhare/core/settings/device_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveAppLocale', () {
    test('German when the device prefers it', () {
      expect(resolveAppLocale(const [Locale('de', 'CH')]), const Locale('de'));
      expect(
        resolveAppLocale(const [Locale('fr'), Locale('de'), Locale('en')]),
        const Locale('de'),
      );
    });

    test('English otherwise, also for unknown languages', () {
      expect(resolveAppLocale(const [Locale('fr')]), const Locale('en'));
      expect(
        resolveAppLocale(const [Locale('en'), Locale('de')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(null), const Locale('en'));
    });
  });

  group('DevicePrefs json', () {
    test('round trip', () {
      const prefs = DevicePrefs(language: 'de', palette: AppPalette.violet);
      final back = DevicePrefs.fromJson(prefs.toJson());
      expect(back.language, 'de');
      expect(back.palette, AppPalette.violet);
    });

    test('unknown values fall back to the defaults', () {
      final prefs = DevicePrefs.fromJson(const {
        'language': 'fr',
        'palette': 'pink',
      });
      expect(prefs.language, isNull);
      expect(prefs.palette, AppPalette.teal);
      expect(DevicePrefs.fromJson(const {}).palette, AppPalette.teal);
    });
  });
}
