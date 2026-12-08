import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/session_storage.dart';

/// The app's colour choices: each seeds the whole colour scheme.
enum AppPalette {
  teal(defaultSeed),
  blue(Color(0xFF3567B5)),
  violet(Color(0xFF7E57B2)),
  pink(Color(0xFFC2457E)),
  coral(Color(0xFFE2684F));

  const AppPalette(this.seed);

  static const defaultSeed = Color(0xFF2F7D6D);

  final Color seed;
}

/// The app languages; English until the member picks another.
const appLanguages = ['en', 'de'];

/// Settings that belong to this device, not to the flat: they stay when the
/// member leaves, and flatmates never see them.
class DevicePrefs {
  const DevicePrefs({
    this.language = 'en',
    this.palette = AppPalette.teal,
    this.notifications = false,
  });

  factory DevicePrefs.fromJson(Map<String, Object?> json) => DevicePrefs(
    language: switch (json['language']) {
      final String l when appLanguages.contains(l) => l,
      _ => 'en',
    },
    palette: switch (json['palette']) {
      // Orange became coral.
      'orange' => AppPalette.coral,
      final p => AppPalette.values.asNameMap()[p] ?? AppPalette.teal,
    },
    notifications: json['notifications'] == true,
  );

  /// `en` or `de`.
  final String language;
  final AppPalette palette;

  /// Putzplan reminders and thank-yous on this device.
  final bool notifications;

  Map<String, Object?> toJson() => {
    'language': language,
    'palette': palette.name,
    'notifications': notifications,
  };

  DevicePrefs copyWith({
    String? language,
    AppPalette? palette,
    bool? notifications,
  }) => DevicePrefs(
    language: language ?? this.language,
    palette: palette ?? this.palette,
    notifications: notifications ?? this.notifications,
  );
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

  Future<void> setLanguage(String language) =>
      _set(state.copyWith(language: language));

  Future<void> setPalette(AppPalette palette) =>
      _set(state.copyWith(palette: palette));

  Future<void> setNotifications({required bool on}) =>
      _set(state.copyWith(notifications: on));

  Future<void> _set(DevicePrefs prefs) {
    state = prefs;
    return ref.read(devicePrefsStoreProvider).save(prefs);
  }
}
