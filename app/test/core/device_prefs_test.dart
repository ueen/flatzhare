import 'dart:ui';

import 'package:flatzhare/core/settings/device_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DevicePrefs json', () {
    test('round trip', () {
      const prefs = DevicePrefs(language: 'de', palette: AppPalette.violet);
      final back = DevicePrefs.fromJson(prefs.toJson());
      expect(back.language, 'de');
      expect(back.palette, AppPalette.violet);
      expect(back.notificationsAsked, isFalse);
      const asked = DevicePrefs(notifications: true, notificationsAsked: true);
      final again = DevicePrefs.fromJson(asked.toJson());
      expect(again.notifications, isTrue);
      expect(again.notificationsAsked, isTrue);
    });

    test('unknown values fall back to the defaults', () {
      final prefs = DevicePrefs.fromJson(const {
        'language': 'fr',
        'palette': 'green',
      });
      expect(prefs.language, isNull);
      expect(prefs.palette, AppPalette.teal);
      expect(DevicePrefs.fromJson(const {}).palette, AppPalette.teal);
      expect(DevicePrefs.fromJson(const {}).language, isNull);
    });

    test('follows the device unless a language was picked', () {
      const follow = DevicePrefs();
      expect(DevicePrefs.fromJson(follow.toJson()).language, isNull);
      const english = DevicePrefs(language: 'en');
      expect(DevicePrefs.fromJson(english.toJson()).language, 'en');
      // Before v2, English was stored as the default: now the device decides.
      expect(DevicePrefs.fromJson(const {'language': 'en'}).language, isNull);
      expect(DevicePrefs.fromJson(const {'language': 'de'}).language, 'de');
    });

    test('picks the first device language the app speaks', () {
      expect(pickLanguage(const [Locale('de', 'CH')]), 'de');
      expect(pickLanguage(const [Locale('fr'), Locale('de')]), 'de');
      expect(pickLanguage(const [Locale('fr')]), 'en');
      expect(pickLanguage(const [Locale('en', 'US'), Locale('de')]), 'en');
      expect(pickLanguage(null), 'en');
    });

    test('orange became coral', () {
      expect(
        DevicePrefs.fromJson(const {'palette': 'orange'}).palette,
        AppPalette.coral,
      );
    });
  });
}
