import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

/// Notifications shown by the app itself (no push server): the Putzplan
/// reminders and thank-yous. An interface, so tests use a fake.
abstract interface class LocalNotifications {
  /// Whether the platform can schedule notifications for later. Browsers
  /// can't, so the web shows thank-yous only.
  bool get canSchedule;

  /// Asks the OS or browser (only after a tap). True when allowed.
  Future<bool> requestPermission();

  /// Whether the OS or browser allows notifications right now.
  Future<bool> isAllowed();

  Future<void> show(
    int id, {
    required String title,
    required String body,
    required String channel,
  });

  /// Shows at [at] (local time on the device), even when the app isn't
  /// running.
  Future<void> schedule(
    int id,
    DateTime at, {
    required String title,
    required String body,
    required String channel,
  });

  /// Removes every scheduled notification.
  Future<void> cancelScheduled();

  /// Removes everything, shown and scheduled.
  Future<void> cancelAll();
}

/// The Android channel all Putzplan notifications go to.
const cleaningChannelId = 'cleaning';

class PluginNotifications implements LocalNotifications {
  PluginNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool>? _ready;

  @override
  bool get canSchedule => !kIsWeb;

  /// Initialises once, on first use: on the web that registers the plugin's
  /// service worker, so only devices that want notifications get it. A
  /// failure is tried again next time.
  Future<bool> _init() => _ready ??= () async {
    final ok = await _initOnce();
    if (!ok) _ready = null;
    return ok;
  }();

  Future<bool> _initOnce() async {
    try {
      return await _plugin.initialize(
            settings: const InitializationSettings(
              android: AndroidInitializationSettings('ic_notification'),
              // Ask only when the member turns notifications on.
              iOS: DarwinInitializationSettings(
                requestAlertPermission: false,
                requestBadgePermission: false,
                requestSoundPermission: false,
              ),
            ),
          ) ??
          false;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb) {
      // Ask first, while the tap still counts as a user gesture (Firefox
      // shows no prompt otherwise), then register the service worker.
      final web = _plugin
          .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin
          >();
      if (web == null) return false;
      if (web.permissionStatus != WebNotificationPermission.granted &&
          !(await web.requestNotificationsPermission() ?? false)) {
        return false;
      }
      return _init();
    }
    if (!await _init()) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<bool> isAllowed() async {
    if (!await _init()) return false;
    if (kIsWeb) {
      return _plugin
              .resolvePlatformSpecificImplementation<
                WebFlutterLocalNotificationsPlugin
              >()
              ?.permissionStatus ==
          WebNotificationPermission.granted;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final options = await ios?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  NotificationDetails _details(String channel, String body) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          cleaningChannelId,
          channel,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(),
      );

  @override
  Future<void> show(
    int id, {
    required String title,
    required String body,
    required String channel,
  }) async {
    if (!await _init()) return;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(channel, body),
    );
  }

  @override
  Future<void> schedule(
    int id,
    DateTime at, {
    required String title,
    required String body,
    required String channel,
  }) async {
    if (!canSchedule || !await _init()) return;
    // In UTC, so the time zone database isn't needed: the reminder fires
    // at the device's local time as of now.
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      notificationDetails: _details(channel, body),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: title,
      body: body,
    );
  }

  @override
  Future<void> cancelScheduled() async {
    if (!canSchedule || !await _init()) return;
    await _plugin.cancelAllPendingNotifications();
  }

  @override
  Future<void> cancelAll() async {
    if (!await _init()) return;
    await _plugin.cancelAll();
  }
}

final localNotificationsProvider = Provider<LocalNotifications>(
  (ref) => PluginNotifications(),
);
