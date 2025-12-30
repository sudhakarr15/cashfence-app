import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../dashboard/unified_recurring_item.dart';
import 'notification_service.dart';
import 'quiet_hours_policy.dart';

class ReminderScheduler {
  /// Schedule reminder for a single recurring item
  static Future<void> schedule({
    required UnifiedRecurringItem item,
    required DateTime scheduledDate,
  }) async {
    final title = _buildTitle(item);
    final body = _buildBody(item);

    // 🔕 Apply quiet hours (Phase 7.1.7)
    final adjustedDate =
        QuietHoursPolicy.apply(scheduledDate);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'renewals',
        'Renewal reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await NotificationService.schedule(
      id: _notificationId(item),
      title: title,
      body: body,
      scheduledDate: adjustedDate,
      details: details,
    );
  }

  /// 🧠 Smart title based on item type/state
  static String _buildTitle(UnifiedRecurringItem item) {
    if (item.isGhost) {
      return 'Possible unused subscription';
    }

    if (item.hasPriceChanged) {
      return 'Price change detected';
    }

    return 'Upcoming payment';
  }

  /// 🧠 Smart body wording
  static String _buildBody(UnifiedRecurringItem item) {
    final amount = item.amount.toStringAsFixed(0);

    if (item.isGhost) {
      return '${item.name} may no longer be in use. Last charged ₹$amount.';
    }

    if (item.hasPriceChanged) {
      return '${item.name} amount has changed. Latest charge ₹$amount.';
    }

    return '${item.name} will renew soon — ₹$amount';
  }

  /// Stable notification id per item
  /// Prevents duplicate reminders across reschedules
  static int _notificationId(UnifiedRecurringItem item) {
    return item.name.hashCode ^
        item.cycleDays ^
        item.lastDate.millisecondsSinceEpoch;
  }
}
