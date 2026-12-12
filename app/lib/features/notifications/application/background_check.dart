import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/settings/device_prefs.dart';
import '../../../core/storage/session_storage.dart';
import '../domain/check_schedule.dart';
import 'flat_notifications.dart';

/// The iOS background task (BGTaskScheduler identifier in AppDelegate.swift
/// and Info.plist). On Android it was the old hourly task, now cancelled.
const cleaningTaskName = 'de.ueen.flatzhare.cleaning';

/// The Android chain of one-off morning checks.
const morningTaskName = 'de.ueen.flatzhare.morning';

/// Runs in a background isolate (Android WorkManager, iOS BGTaskScheduler):
/// fetches the Putzplan and the to-dos, shows what's new, plans the
/// reminders again and books the next morning check. Any problem (no
/// network, locked keychain, left the flat) skips quietly until then.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    try {
      await runBackgroundCheck();
    } on Object catch (e) {
      debugPrint('Background check skipped: $e');
    }
    try {
      await scheduleNextCheck(fromWorker: true);
    } on Object catch (e) {
      debugPrint('Next background check not booked: $e');
    }
    return true;
  });
}

Future<void> runBackgroundCheck() async {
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
    final api = container.read(apiProvider);
    final notifications = container.read(localNotificationsProvider);
    final l = localizationsFor(prefs);
    final now = DateTime.now();
    final mode = alertMode(inFront: false, now: now);
    try {
      final overview = await api.cleaning.getCleaning();
      final seen = await notifyCleaning(
        overview: overview,
        seen: seenFromJson(await storage.readCleaningSeen()),
        meId: flat.meId,
        me: flat.members.where((m) => m.id == flat.meId).firstOrNull,
        notifications: notifications,
        l: l,
        mode: mode,
        now: now,
      );
      if (seen != null) await storage.saveCleaningSeen(seenToJson(seen));
    } on Object catch (e) {
      debugPrint('Putzplan check skipped: $e');
    }
    final list = await api.todos.listTodos();
    final seen = await notifyTodos(
      items: list.items,
      seen: await storage.readTodosSeen(),
      meId: flat.meId,
      notifications: notifications,
      l: l,
      mode: mode,
    );
    if (seen != null) await storage.saveTodosSeen(seen);
  } finally {
    container.dispose();
  }
}

/// Sets up the background runtime and books the next morning check; once
/// per app start, mobile only.
Future<void> initBackgroundCheck({required bool enabled}) async {
  if (kIsWeb) return;
  await Workmanager().initialize(callbackDispatcher);
  if (enabled) await scheduleNextCheck();
}

/// Books the next check at the next of [checkTimes] (while there is a
/// network). iOS may start it later; Android runs it close to the time.
/// [fromWorker]: called by the running check itself, which on Android
/// queues after it instead of replacing it.
Future<void> scheduleNextCheck({bool fromWorker = false}) async {
  if (kIsWeb) return;
  final now = DateTime.now();
  final delay = nextCheckAt(now).difference(now);
  final constraints = Constraints(networkType: NetworkType.connected);
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // Same identifier: replaces the pending request with the new start.
    await Workmanager().registerPeriodicTask(
      cleaningTaskName,
      cleaningTaskName,
      frequency: const Duration(hours: 12),
      initialDelay: delay,
      constraints: constraints,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
    return;
  }
  await Workmanager().registerOneOffTask(
    morningTaskName,
    morningTaskName,
    initialDelay: delay,
    constraints: constraints,
    existingWorkPolicy: fromWorker
        ? ExistingWorkPolicy.append
        : ExistingWorkPolicy.replace,
  );
  // The hourly task of older versions.
  if (!fromWorker) await Workmanager().cancelByUniqueName(cleaningTaskName);
}

Future<void> cancelBackgroundCheck() async {
  if (kIsWeb) return;
  await Workmanager().cancelByUniqueName(cleaningTaskName);
  await Workmanager().cancelByUniqueName(morningTaskName);
}

/// Turns the background check on and off; a provider, so tests skip it.
class BackgroundCheck {
  const BackgroundCheck();

  Future<void> register() => initBackgroundCheck(enabled: true);

  Future<void> cancel() => cancelBackgroundCheck();
}

final backgroundCheckProvider = Provider<BackgroundCheck>(
  (ref) => const BackgroundCheck(),
);
