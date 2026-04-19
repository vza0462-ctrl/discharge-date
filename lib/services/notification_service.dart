import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/event_model.dart';

class NotificationService {
  const NotificationService._();

  static const int scheduledOccurrenceCount = 24;
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    await _configureLocalTimeZone();

    const androidSettings = AndroidInitializationSettings('ic_notification');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    _initialized = true;
  }

  static Future<bool> requestPermissions() async {
    await initialize();

    var granted = true;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final notificationGranted =
          await android.requestNotificationsPermission() ?? true;
      final exactAlarmGranted =
          await android.requestExactAlarmsPermission() ?? true;

      return notificationGranted && exactAlarmGranted;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      granted =
          await ios.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }

    return granted;
  }

  static Future<bool> scheduleEventReminders(
    EventModel event, {
    bool requestPermission = false,
  }) async {
    await initialize();

    if (requestPermission) {
      final granted = await requestPermissions();
      if (!granted) {
        return false;
      }
    }

    await cancelEventReminders(event.id);

    final firstOccurrence = _nextOccurrenceAfterNow(
      event.targetDate,
      event.notificationInterval.days,
    );

    try {
      for (var index = 0; index < scheduledOccurrenceCount; index++) {
        final scheduledDate = _addDaysKeepingTime(
          firstOccurrence,
          event.notificationInterval.days * index,
        );

        await _plugin.zonedSchedule(
          id: _notificationIdFor(event.id, index),
          title: 'Nhắc sự kiện',
          body: '${event.title} đang chờ bạn mở lại.',
          scheduledDate: scheduledDate,
          notificationDetails: _notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: event.id,
        );
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> rescheduleEventReminders(
    List<EventModel> events, {
    bool requestPermission = false,
  }) async {
    if (requestPermission) {
      final granted = await requestPermissions();
      if (!granted) {
        return false;
      }
    }

    var allScheduled = true;

    for (final event in events) {
      final scheduled = await scheduleEventReminders(event);
      allScheduled = allScheduled && scheduled;
    }

    return allScheduled;
  }

  static Future<void> cancelEventReminders(String eventId) async {
    await initialize();

    for (var index = 0; index < scheduledOccurrenceCount; index++) {
      await _plugin.cancel(id: _notificationIdFor(eventId, index));
    }
  }

  static Future<void> cancelEventRemindersFor(List<EventModel> events) async {
    for (final event in events) {
      await cancelEventReminders(event.id);
    }
  }

  static Future<void> _configureLocalTimeZone() async {
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  static tz.TZDateTime _nextOccurrenceAfterNow(
    DateTime startDateTime,
    int intervalDays,
  ) {
    final localStart = tz.TZDateTime.from(startDateTime, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (localStart.isAfter(now)) {
      return localStart;
    }

    final elapsedDays = now.difference(localStart).inDays;
    var intervalsToSkip = (elapsedDays ~/ intervalDays) + 1;
    var next = _addDaysKeepingTime(localStart, intervalDays * intervalsToSkip);

    while (!next.isAfter(now)) {
      intervalsToSkip++;
      next = _addDaysKeepingTime(localStart, intervalDays * intervalsToSkip);
    }

    return next;
  }

  static tz.TZDateTime _addDaysKeepingTime(tz.TZDateTime dateTime, int days) {
    return tz.TZDateTime(
      tz.local,
      dateTime.year,
      dateTime.month,
      dateTime.day + days,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );
  }

  static int _notificationIdFor(String eventId, int index) {
    final baseId = _stablePositiveHash(eventId) % 1000000000;

    return baseId + index;
  }

  static int _stablePositiveHash(String value) {
    var hash = 0;

    for (final unit in value.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }

    return hash;
  }

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'event_reminders',
      'Nhắc sự kiện',
      channelDescription: 'Nhắc lại các sự kiện đã lưu trong app.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );
}
