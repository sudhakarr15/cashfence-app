import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin
      _notifications = FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  /// Call once on app startup
  static Future<void> init() async {
    if (_initialized) return;

    // Initialize timezone database
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(initSettings);

    await _createChannels();

    _initialized = true;
  }

  /// Android notification channels (MANDATORY)
  static Future<void> _createChannels() async {
    const renewalChannel = AndroidNotificationChannel(
      'renewals',
      'Renewal reminders',
      description:
          'Alerts before subscriptions and recharges renew',
      importance: Importance.high,
    );

    const alertChannel = AndroidNotificationChannel(
      'alerts',
      'Important alerts',
      description:
          'Ghost subscriptions and price change alerts',
      importance: Importance.high,
    );

    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      renewalChannel,
    );

    await androidPlugin?.createNotificationChannel(
      alertChannel,
    );
  }

  /// 🔔 Simple immediate test notification
  static Future<void> showTestNotification() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'renewals',
        'Renewal reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _notifications.show(
      1000,
      'CashFence',
      'Notifications are working 🎉',
      details,
    );
  }

  /// 🔔 Test notification after 5 seconds (Phase 7.0.2.4)
  static Future<void> showDelayedTestNotification() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'renewals',
        'Renewal reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _notifications.zonedSchedule(
      9999,
      'CashFence Test',
      'Notification system is working ✅',
      tz.TZDateTime.now(tz.local).add(
        const Duration(seconds: 5),
      ),
      details,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
