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

  /// Android notification channels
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

  /// Generic scheduler
  static Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required NotificationDetails details,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(
        scheduledDate,
        tz.local,
      ),
      details,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// ❌ Cancel a single notification
  static Future<void> cancel(int id) async {
    await _notifications.cancel(id);
  }

  /// ❌ Cancel ALL scheduled notifications
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  /// Test notification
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
}
