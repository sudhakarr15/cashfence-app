import 'unified_recurring_item.dart';

class RenewalInfo {
  final DateTime nextDate;
  final int daysRemaining;
  final bool isOverdue;
  final bool isDueSoon;

  RenewalInfo({
    required this.nextDate,
    required this.daysRemaining,
    required this.isOverdue,
    required this.isDueSoon,
  });
}

class RenewalCalculator {
  /// Core logic for next renewal
  static RenewalInfo calculate(
    UnifiedRecurringItem item, {
    int dueSoonThresholdDays = 5,
  }) {
    final now = DateTime.now();

    // Base expected next date
    DateTime next =
        item.lastDate.add(Duration(days: item.cycleDays));

    // If lastDate is very old, roll forward
    while (next.isBefore(now)) {
      next = next.add(Duration(days: item.cycleDays));
    }

    final daysRemaining =
        next.difference(now).inDays;

    final isOverdue =
        daysRemaining < 0;

    final isDueSoon =
        !isOverdue &&
        daysRemaining <= dueSoonThresholdDays;

    return RenewalInfo(
      nextDate: next,
      daysRemaining: daysRemaining,
      isOverdue: isOverdue,
      isDueSoon: isDueSoon,
    );
  }
}
