import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/session_storage.dart';

/// The app's four colour choices: each seeds the whole colour scheme.
enum AppPalette {
  teal(defaultSeed),
  blue(Color(0xFF3567B5)),
  violet(Color(0xFF7E57B2)),
  orange(Color(0xFFC0602E));

  const AppPalette(this.seed);

  static const defaultSeed = Color(0xFF2F7D6D);

  final Color seed;
}

/// The app languages. English is the default for any other device language.
const appLanguages = ['en', 'de'];

/// Settings that belong to this device, not to the flat: they stay when the
/// member leaves, and flatmates never see them.
class DevicePrefs {
  const DevicePrefs({this.language, this.palette = AppPalette.teal});

  factory DevicePrefs.fromJson(Map<String, Object?> json) => DevicePrefs(
    language: switch (json['language']) {
      final String l when appLanguages.contains(l) => l,
      _ => null,
    },
    palette: AppPalette.values.asNameMap()[json['palette']] ?? AppPalette.teal,
  );

  /// `en`, `de`, or null to follow the device.
  final String? language;
  final AppPalette palette;

  Map<String, Object?> toJson() => {
    'language': language,
    'palette': palette.name,
  };
}

/// The app's language for the device's preferred [locales]: German when the
/// device prefers it over English, otherwise English.
Locale resolveAppLocale(List<Locale>? locales) {
  for (final l in locales ?? const <Locale>[]) {
    if (appLanguages.contains(l.languageCode)) return Locale(l.languageCode);
  }
  return const Locale('en');
}

/// Where the device keeps its preferences.
abstract interface class DevicePrefsStore {
  Future<void> save(DevicePrefs prefs);
}

class _SessionDevicePrefsStore implements DevicePrefsStore {
  _SessionDevicePrefsStore(this._storage);

  final SessionStorage _storage;

  @override
  Future<void> save(DevicePrefs prefs) =>
      _storage.saveDevicePrefs(prefs.toJson());
}

final devicePrefsStoreProvider = Provider<DevicePrefsStore>(
  (ref) => _SessionDevicePrefsStore(ref.watch(sessionStorageProvider)),
);

/// What was stored when the app started (main reads it before the first
/// frame, so the app never flashes the wrong language or colour).
final initialDevicePrefsProvider = Provider<DevicePrefs>(
  (ref) => const DevicePrefs(),
);

final devicePrefsProvider =
    NotifierProvider<DevicePrefsController, DevicePrefs>(
      DevicePrefsController.new,
    );

class DevicePrefsController extends Notifier<DevicePrefs> {
  @override
  DevicePrefs build() => ref.watch(initialDevicePrefsProvider);

  Future<void> setLanguage(String? language) =>
      _set(DevicePrefs(language: language, palette: state.palette));

  Future<void> setPalette(AppPalette palette) =>
      _set(DevicePrefs(language: state.language, palette: palette));

  Future<void> _set(DevicePrefs prefs) {
    state = prefs;
    return ref.read(devicePrefsStoreProvider).save(prefs);
  }
}
