import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> initialize() async {
    // Initialize timezone data
    try {
      tz.initializeTimeZones();
      print('Timezone data initialized');
    } catch (e) {
      print('Error initializing timezone: $e');
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);
    await _notificationsPlugin.initialize(initializationSettings);
    print('NotificationService plugin initialized');
  }

  Future<void> scheduleNotification(TimeOfDay time) async {
    final now = DateTime.now();
    var scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    print('Preparing to schedule notification for local time: $scheduledTime');

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'vocabulary_reminder',
      'Vocabulary Reminder',
      channelDescription: 'Daily reminders to learn new vocabulary',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails =
    NotificationDetails(android: androidDetails);

    // Try using zonedSchedule with timezone
    try {
      final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      await _notificationsPlugin.zonedSchedule(
        0,
        'notification_title'.tr(),
        'notification_body'.tr(),
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      print('Scheduled notification at $tzScheduledTime');
    } catch (e) {
      print('Error scheduling with zonedSchedule: $e');
    }
  }



  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    print('Cancelled all notifications');
  }
}