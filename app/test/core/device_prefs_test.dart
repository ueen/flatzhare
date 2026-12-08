import 'package:flatzhare/core/settings/device_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
        'palette': 'green',
      });
      expect(prefs.language, 'en');
      expect(prefs.palette, AppPalette.teal);
      expect(DevicePrefs.fromJson(const {}).palette, AppPalette.teal);
      expect(DevicePrefs.fromJson(const {}).language, 'en');
    });

    test('orange became coral', () {
      expect(
        DevicePrefs.fromJson(const {'palette': 'orange'}).palette,
        AppPalette.coral,
      );
    });
  });
}
