import '../dashboard/unified_recurring_item.dart';

class ReminderRules {
  /// Days before renewal to notify
  static const int reminderOffsetDays = 3;

  /// Compute reminder date for a recurring item
  static DateTime? calculateReminderDate(
    UnifiedRecurringItem item,
  ) {
    if (item.cycleDays <= 0) return null;

    final nextRenewal =
        item.lastDate.add(Duration(days: item.cycleDays));

    final reminderBaseDate =
        nextRenewal.subtract(
          const Duration(days: reminderOffsetDays),
        );

    // ❌ Don’t notify in the past
    if (reminderBaseDate.isBefore(DateTime.now())) {
      return null;
    }

    // ✅ Apply staggered time (Phase 7.1.5)
    return _applyStaggeredTime(
      reminderBaseDate,
      item,
    );
  }

  /// Spread notifications across realistic hours
  static DateTime _applyStaggeredTime(
    DateTime date,
    UnifiedRecurringItem item,
  ) {
    // Stable pseudo-random hour per item
    final hash = item.name.hashCode.abs();

    // Either 9:30 AM or 6:30 PM
    final hour = (hash % 2 == 0) ? 9 : 18;
    const minute = 30;

    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
  }
}
