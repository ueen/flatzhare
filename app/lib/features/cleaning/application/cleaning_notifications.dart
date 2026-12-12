import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/settings/device_prefs.dart';
import '../../../core/storage/session_storage.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/cleaning_repository.dart';
import '../domain/cleaning_alerts.dart';
import 'background_check.dart';

/// Reminders use ids from here on, one per day.
const reminderIdBase = 1000;

/// When the morning reminder shows, local time.
const reminderHour = 9;

/// Thank-yous use ids from here on, one per task (a newer one replaces it).
const doneAlertIdBase = 100000;

/// Looks at [overview], shows thank-yous for what others did (when
/// [showAlerts]) and plans the reminders of the coming days (where the
/// platform can). Returns what to remember for the next check.
Future<Map<String, SeenTask>> notifyCleaning({
  required CleaningOverview overview,
  required Map<String, SeenTask>? seen,
  required String meId,
  required Member? me,
  required LocalNotifications notifications,
  required AppLocalizations l,
  required bool showAlerts,
  required DateTime now,
}) async {
  final checked = checkCompletions(overview, seen, meId);
  if (showAlerts) {
    for (final alert in checked.alerts) {
      final text = doneAlertText(l, alert);
      await notifications.show(
        doneAlertIdBase + stableHash(alert.taskId) % 900000,
        title: text.title,
        body: text.body,
        channel: l.notifyChannel,
      );
    }
  }
  if (notifications.canSchedule) {
    await notifications.cancelScheduled();
    for (final (i, r) in planReminders(overview, me).indexed) {
      final at = DateTime(
        int.parse(r.day.substring(0, 4)),
        int.parse(r.day.substring(5, 7)),
        int.parse(r.day.substring(8, 10)),
        reminderHour,
      );
      if (!at.isAfter(now)) continue;
      final text = reminderText(l, r);
      await notifications.schedule(
        reminderIdBase + i,
        at,
        title: text.title,
        body: text.body,
        channel: l.notifyChannel,
      );
    }
  }
  return checked.seen;
}

Map<String, SeenTask>? seenFromJson(Map<String, Object?>? json) {
  if (json == null) return null;
  try {
    return {
      for (final e in json.entries)
        e.key: SeenTask.fromJson(e.value! as Map<String, Object?>),
    };
  } on Object {
    return null;
  }
}

Map<String, Object?> seenToJson(Map<String, SeenTask> seen) => {
  for (final e in seen.entries) e.key: e.value.toJson(),
};

/// The texts in the device's app language, without a BuildContext (for the
/// background check and the checks the app runs while in the foreground).
AppLocalizations localizationsFor(DevicePrefs prefs) =>
    lookupAppLocalizations(Locale(prefs.effectiveLanguage));

/// The Putzplan notifications of this device: turning them on and off, and
/// a check after every sync while the app runs.
class CleaningNotifications {
  CleaningNotifications(this._ref);

  final Ref _ref;
  Future<void> _last = Future.value();

  LocalNotifications get _notifications =>
      _ref.read(localNotificationsProvider);

  /// Asks for permission and, when given, turns notifications on. False
  /// when the OS or browser said no.
  Future<bool> enable() async {
    if (!await _notifications.requestPermission()) return false;
    await _ref.read(devicePrefsProvider.notifier).setNotifications(on: true);
    try {
      await _ref.read(cleaningBackgroundProvider).register();
    } on Object {
      // Then only while the app runs; reminders are planned either way.
    }
    // The first check runs on its own, so the switch answers at once.
    final overview = _ref.read(cleaningOverviewProvider).value;
    if (overview != null) unawaited(check(overview));
    return true;
  }

  Future<void> disable() async {
    await _ref.read(devicePrefsProvider.notifier).setNotifications(on: false);
    try {
      await _ref.read(cleaningBackgroundProvider).cancel();
    } on Object {
      // Not registered; the check also skips while notifications are off.
    }
    await _notifications.cancelAll();
  }

  /// Runs after each change of the Putzplan. Thank-yous only show while the
  /// app isn't in front (in front, the list shows it). Checks never overlap.
  Future<void> check(CleaningOverview overview) =>
      _last = _last.then((_) => _check(overview)).catchError((Object _) {});

  Future<void> _check(CleaningOverview overview) async {
    final prefs = _ref.read(devicePrefsProvider);
    final flat = _ref.read(sessionControllerProvider).value;
    if (!prefs.notifications || flat == null) return;
    final storage = _ref.read(sessionStorageProvider);
    final seen = await notifyCleaning(
      overview: overview,
      seen: seenFromJson(await storage.readCleaningSeen()),
      meId: flat.meId,
      me: flat.members.where((m) => m.id == flat.meId).firstOrNull,
      notifications: _notifications,
      l: localizationsFor(prefs),
      showAlerts:
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed,
      now: DateTime.now(),
    );
    await storage.saveCleaningSeen(seenToJson(seen));
  }
}

final cleaningNotificationsProvider = Provider<CleaningNotifications>(
  CleaningNotifications.new,
);
