import '../dashboard/unified_recurring_item.dart';
import 'reminder_rules.dart';
import 'reminder_scheduler.dart';

class AutoReminderEngine {
  /// Schedule reminders for all recurring items
  static Future<void> scheduleAll(
    List<UnifiedRecurringItem> items,
  ) async {
    for (final item in items) {
      // Skip ghost subscriptions
      if (item.isGhost) continue;

      final reminderDate =
          ReminderRules.calculateReminderDate(item);

      if (reminderDate == null) continue;

      await ReminderScheduler.schedule(
        item: item,
        scheduledDate: reminderDate,
      );
    }
  }
}
