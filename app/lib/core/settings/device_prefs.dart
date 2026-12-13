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

/// The app languages.
const appLanguages = ['en', 'de'];

/// The first of [locales] (the device's or browser's languages, most
/// preferred first) that the app speaks; English if none.
String pickLanguage(Iterable<Locale>? locales) {
  for (final locale in locales ?? const <Locale>[]) {
    if (appLanguages.contains(locale.languageCode)) return locale.languageCode;
  }
  return 'en';
}

/// The language the device or browser asks for.
String deviceLanguage() => pickLanguage(PlatformDispatcher.instance.locales);

/// Settings that belong to this device, not to the flat: they stay when the
/// member leaves, and flatmates never see them.
class DevicePrefs {
  const DevicePrefs({
    this.language,
    this.palette = AppPalette.teal,
    this.notifications = false,
    this.notificationsAsked = false,
  });

  factory DevicePrefs.fromJson(Map<String, Object?> json) => DevicePrefs(
    language: switch (json['language']) {
      // Before v2 English was stored as the default, not as a choice.
      'en' when json['v'] != 2 => null,
      final String l when appLanguages.contains(l) => l,
      _ => null,
    },
    palette: switch (json['palette']) {
      // Orange became coral.
      'orange' => AppPalette.coral,
      final p => AppPalette.values.asNameMap()[p] ?? AppPalette.teal,
    },
    notifications: json['notifications'] == true,
    notificationsAsked: json['notificationsAsked'] == true,
  );

  /// `en` or `de` as picked by the member; null follows the device.
  final String? language;

  /// The language the app shows.
  String get effectiveLanguage => language ?? deviceLanguage();
  final AppPalette palette;

  /// Putzplan reminders and thank-yous on this device.
  final bool notifications;

  /// The phone app asked once whether to turn [notifications] on, so it
  /// doesn't ask again (the switch in Settings stays).
  final bool notificationsAsked;

  Map<String, Object?> toJson() => {
    'v': 2,
    'language': language,
    'palette': palette.name,
    'notifications': notifications,
    'notificationsAsked': notificationsAsked,
  };

  DevicePrefs copyWith({
    AppPalette? palette,
    bool? notifications,
    bool? notificationsAsked,
  }) => DevicePrefs(
    language: language,
    palette: palette ?? this.palette,
    notifications: notifications ?? this.notifications,
    notificationsAsked: notificationsAsked ?? this.notificationsAsked,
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

  /// [language] null follows the device.
  Future<void> setLanguage(String? language) => _set(
    DevicePrefs(
      language: language,
      palette: state.palette,
      notifications: state.notifications,
      notificationsAsked: state.notificationsAsked,
    ),
  );

  Future<void> setPalette(AppPalette palette) =>
      _set(state.copyWith(palette: palette));

  Future<void> setNotifications({required bool on}) =>
      _set(state.copyWith(notifications: on));

  Future<void> markNotificationsAsked() =>
      _set(state.copyWith(notificationsAsked: true));

  Future<void> _set(DevicePrefs prefs) {
    state = prefs;
    return ref.read(devicePrefsStoreProvider).save(prefs);
  }
}
