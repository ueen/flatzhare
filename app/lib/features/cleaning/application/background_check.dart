import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/settings/device_prefs.dart';
import '../../../core/storage/session_storage.dart';
import 'cleaning_notifications.dart';

/// The background task's name; on iOS also its BGTaskScheduler identifier
/// (AppDelegate.swift and Info.plist).
const cleaningTaskName = 'de.ueen.flatzhare.cleaning';

/// Runs in a background isolate (Android WorkManager, iOS BGTaskScheduler):
/// fetches the Putzplan, thanks whoever finished something and plans the
/// reminders again. Any problem (no network, locked keychain, left the
/// flat) skips quietly until the next run.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    try {
      await runCleaningBackgroundCheck();
    } on Object catch (e) {
      debugPrint('Cleaning background check skipped: $e');
    }
    return true;
  });
}

Future<void> runCleaningBackgroundCheck() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = SessionStorage();
  final prefs = DevicePrefs.fromJson(await storage.readDevicePrefs());
  if (!prefs.notifications) return;
  if (await storage.readToken() == null) return;
  final flat = await storage.readState();
  if (flat == null) return;
  final info = await PackageInfo.fromPlatform();
  final container = ProviderContainer(
    overrides: [
      appVersionProvider.overrideWithValue(info.version),
      sessionStorageProvider.overrideWithValue(storage),
    ],
  );
  try {
    final overview = await container.read(apiProvider).cleaning.getCleaning();
    final seen = await notifyCleaning(
      overview: overview,
      seen: seenFromJson(await storage.readCleaningSeen()),
      meId: flat.meId,
      me: flat.members.where((m) => m.id == flat.meId).firstOrNull,
      notifications: container.read(localNotificationsProvider),
      l: localizationsFor(prefs),
      showAlerts: true,
      now: DateTime.now(),
    );
    await storage.saveCleaningSeen(seenToJson(seen));
  } finally {
    container.dispose();
  }
}

/// Sets up the background runtime; once per app start, mobile only.
Future<void> initCleaningBackground() async {
  if (kIsWeb) return;
  await Workmanager().initialize(callbackDispatcher);
}

/// About once an hour while there is a network; the OS picks the moment
/// (iOS decides by how often the app is used).
Future<void> registerCleaningBackgroundCheck() async {
  if (kIsWeb) return;
  await Workmanager().registerPeriodicTask(
    cleaningTaskName,
    cleaningTaskName,
    frequency: const Duration(hours: 1),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
}

Future<void> cancelCleaningBackgroundCheck() async {
  if (kIsWeb) return;
  await Workmanager().cancelByUniqueName(cleaningTaskName);
}

/// Turns the background check on and off; a provider, so tests skip it.
class CleaningBackground {
  const CleaningBackground();

  Future<void> register() => registerCleaningBackgroundCheck();

  Future<void> cancel() => cancelCleaningBackgroundCheck();
}

final cleaningBackgroundProvider = Provider<CleaningBackground>(
  (ref) => const CleaningBackground(),
);
