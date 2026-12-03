import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Handles both remote push (Firebase Cloud Messaging) and the offline
/// weekly "check your kit" local reminder, so reminders keep working even
/// without a configured Firebase backend.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const _weeklyReminderId = 1001;

  static Future<void> init() async {
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      developer.log('FCM token: $token', name: 'NotificationService');
    } catch (e) {
      developer.log('Firebase Messaging unavailable: $e', name: 'NotificationService');
    }
  }

  static Future<void> scheduleWeeklyReminder() async {
    await _local.zonedSchedule(
      _weeklyReminderId,
      'Check your emergency kit',
      'Review your preparedness checklist and update anything that has expired.',
      _nextSundayNineAm(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_reminder',
          'Weekly reminders',
          channelDescription: 'Weekly prompts to review your emergency checklist',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelWeeklyReminder() async {
    await _local.cancel(_weeklyReminderId);
  }

  /// Schedules a one-off local reminder, used alongside the calendar
  /// integration for perishable expiry dates and kit checks.
  static Future<void> scheduleOneOff({
    required int id,
    required String title,
    required String body,
    required DateTime date,
  }) async {
    final scheduled = tz.TZDateTime.from(date, tz.local);
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) return;
    await _local.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'one_off_reminder',
          'Reminders',
          channelDescription: 'Expiry and kit-check reminders',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static tz.TZDateTime _nextSundayNineAm() {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
    while (scheduled.weekday != DateTime.sunday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
