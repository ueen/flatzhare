import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/settings/device_prefs.dart';
import '../../../core/storage/session_storage.dart';
import '../../../l10n/app_localizations.dart';
import '../../cleaning/data/cleaning_repository.dart';
import '../../cleaning/domain/cleaning_alerts.dart';
import '../../flat/application/session_controller.dart';
import '../../todos/domain/todo_alerts.dart';
import '../domain/check_schedule.dart';
import 'background_check.dart';

/// The Putzplan reminder of a day: one id per weekday-ish slot, so the
/// planned week never shares an id and yesterday's is easy to clear.
const reminderIdBase = 1000;
const reminderSlots = 8;

/// When the morning reminder shows, local time.
const reminderHour = 9;

/// The thank-you and the to-do alert: one each, a newer one replaces it.
const doneAlertId = 2000;
const todoAlertId = 3000;

int reminderId(String day) => reminderIdBase + epochDay(day) % reminderSlots;

/// Looks at [overview], shows one thank-you for what others did (see
/// [mode]) and plans the reminders of the coming days (where the platform
/// can). Every reminder but today's shown one is cleared first, so at most
/// one Putzplan reminder is in the tray. Returns what to remember.
Future<Map<String, SeenTask>?> notifyCleaning({
  required CleaningOverview overview,
  required Map<String, SeenTask>? seen,
  required String meId,
  required Member? me,
  required LocalNotifications notifications,
  required AppLocalizations l,
  required AlertMode mode,
  required DateTime now,
}) async {
  final checked = checkCompletions(overview, seen, meId);
  if (mode == AlertMode.show && checked.alerts.isNotEmpty) {
    final text = doneAlertsText(l, checked.alerts);
    await notifications.show(
      doneAlertId,
      title: text.title,
      body: text.body,
      channel: l.notifyChannel,
    );
  }
  if (notifications.canSchedule) {
    final planned = {for (final r in planReminders(overview, me)) r.day: r};
    // Today and the week ahead; the last day's slot is yesterday's.
    for (var i = 0; i < reminderSlots; i++) {
      final day = addDays(overview.today, i);
      final reminder = i < reminderSlots - 1 ? planned[day] : null;
      final id = reminderId(day);
      final at = dayAt(day, reminderHour);
      if (!at.isAfter(now)) {
        // Today's has shown: it stays until nothing is left to do today.
        if (reminder == null || !reminder.isDue) {
          await notifications.cancel(id);
        }
        continue;
      }
      await notifications.cancel(id);
      if (reminder == null) continue;
      final text = reminderText(l, reminder);
      await notifications.schedule(
        id,
        at,
        title: text.title,
        body: text.body,
        channel: l.notifyChannel,
      );
    }
  }
  return mode == AlertMode.hold && seen != null ? seen : checked.seen;
}

/// Shows one alert for important to-dos others added since the last check
/// (see [mode]). Returns the ids to remember.
Future<List<String>?> notifyTodos({
  required List<Todo> items,
  required List<String>? seen,
  required String meId,
  required LocalNotifications notifications,
  required AppLocalizations l,
  required AlertMode mode,
}) async {
  final checked = checkPriorityTodos(items, seen, meId);
  if (mode == AlertMode.hold && seen != null) return seen;
  if (mode == AlertMode.show && checked.fresh.isNotEmpty) {
    final text = todoAlertText(l, checked.fresh);
    await notifications.show(
      todoAlertId,
      title: text.title,
      body: text.body,
      channel: l.notifyChannel,
    );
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

/// The notifications of this device: turning them on and off, and a check
/// after every new Putzplan or to-do list while the app runs.
class FlatNotifications {
  FlatNotifications(this._ref);

  final Ref _ref;
  Future<void> _last = Future.value();

  /// What the last checks saw, so an unchanged sync doesn't plan again.
  Object? _lastCleaning;
  Object? _lastTodos;

  LocalNotifications get _notifications =>
      _ref.read(localNotificationsProvider);

  /// Asks for permission and, when given, turns notifications on. False
  /// when the OS or browser said no.
  Future<bool> enable() async {
    if (!await _notifications.requestPermission()) return false;
    await _ref.read(devicePrefsProvider.notifier).setNotifications(on: true);
    try {
      await _ref.read(backgroundCheckProvider).register();
    } on Object {
      // Then only while the app runs; reminders are planned either way.
    }
    // The first checks run on their own, so the switch answers at once.
    _lastCleaning = _lastTodos = null;
    final overview = _ref.read(cleaningOverviewProvider).value;
    if (overview != null) unawaited(checkCleaning(overview));
    return true;
  }

  /// The phone app asks once, the first time a flat is open: without it
  /// notifications stay off until someone finds the switch in Settings.
  /// The web waits for the switch (browsers want a tap before they ask).
  Future<void> askOnce() async {
    if (kIsWeb) return;
    final prefs = _ref.read(devicePrefsProvider);
    if (prefs.notifications || prefs.notificationsAsked) return;
    await _ref.read(devicePrefsProvider.notifier).markNotificationsAsked();
    await enable();
  }

  Future<void> disable() async {
    await _ref.read(devicePrefsProvider.notifier).setNotifications(on: false);
    try {
      await _ref.read(backgroundCheckProvider).cancel();
    } on Object {
      // Not registered; the check also skips while notifications are off.
    }
    await _notifications.cancelAll();
  }

  /// Runs after each change of the Putzplan. Checks never overlap.
  Future<void> checkCleaning(CleaningOverview overview) =>
      _queue(() => _checkCleaning(overview));

  /// Runs after each change of the to-do list.
  Future<void> checkTodos(List<Todo> items) => _queue(() => _checkTodos(items));

  Future<void> _queue(Future<void> Function() check) =>
      _last = _last.then((_) => check()).catchError((Object _) {});

  ({DevicePrefs prefs, FlatState flat, DateTime now, AlertMode mode})?
  _context() {
    final prefs = _ref.read(devicePrefsProvider);
    final flat = _ref.read(sessionControllerProvider).value;
    if (!prefs.notifications || flat == null) return null;
    final now = DateTime.now();
    // In front, the screens show the news.
    final inFront =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    return (
      prefs: prefs,
      flat: flat,
      now: now,
      mode: alertMode(inFront: inFront, now: now),
    );
  }

  Future<void> _checkCleaning(CleaningOverview overview) async {
    final c = _context();
    if (c == null) return;
    // The same Putzplan on the same day: nothing new to show or plan.
    final key = (overview, c.now.day, c.mode);
    if (key == _lastCleaning) return;
    _lastCleaning = key;
    final storage = _ref.read(sessionStorageProvider);
    final seen = await notifyCleaning(
      overview: overview,
      seen: seenFromJson(await storage.readCleaningSeen()),
      meId: c.flat.meId,
      me: c.flat.members.where((m) => m.id == c.flat.meId).firstOrNull,
      notifications: _notifications,
      l: localizationsFor(c.prefs),
      mode: c.mode,
      now: c.now,
    );
    if (seen != null) await storage.saveCleaningSeen(seenToJson(seen));
  }

  Future<void> _checkTodos(List<Todo> items) async {
    final c = _context();
    if (c == null) return;
    final key = (items, c.mode);
    if (key == _lastTodos) return;
    _lastTodos = key;
    final storage = _ref.read(sessionStorageProvider);
    final seen = await notifyTodos(
      items: items,
      seen: await storage.readTodosSeen(),
      meId: c.flat.meId,
      notifications: _notifications,
      l: localizationsFor(c.prefs),
      mode: c.mode,
    );
    if (seen != null) await storage.saveTodosSeen(seen);
  }
}

final flatNotificationsProvider = Provider<FlatNotifications>(
  FlatNotifications.new,
);
