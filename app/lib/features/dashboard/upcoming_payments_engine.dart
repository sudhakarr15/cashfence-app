import 'unified_recurring_item.dart';
import 'renewal_calculator.dart';

class UpcomingPayment {
  final UnifiedRecurringItem item;
  final RenewalInfo renewal;

  UpcomingPayment({
    required this.item,
    required this.renewal,
  });
}

class UpcomingPaymentsResult {
  final List<UpcomingPayment> overdue;
  final List<UpcomingPayment> dueSoon;
  final List<UpcomingPayment> upcoming;

  UpcomingPaymentsResult({
    required this.overdue,
    required this.dueSoon,
    required this.upcoming,
  });
}

class UpcomingPaymentsEngine {
  static UpcomingPaymentsResult build(
    List<UnifiedRecurringItem> items, {
    int dueSoonThresholdDays = 5,
    int lookAheadDays = 30,
  }) {
    final List<UpcomingPayment> overdue = [];
    final List<UpcomingPayment> dueSoon = [];
    final List<UpcomingPayment> upcoming = [];

    for (final item in items) {
      final renewal = RenewalCalculator.calculate(
        item,
        dueSoonThresholdDays: dueSoonThresholdDays,
      );

      final payment = UpcomingPayment(
        item: item,
        renewal: renewal,
      );

      if (renewal.isOverdue) {
        overdue.add(payment);
      } else if (renewal.isDueSoon) {
        dueSoon.add(payment);
      } else if (renewal.daysRemaining <= lookAheadDays) {
        upcoming.add(payment);
      }
    }

    // Sort all buckets by nearest renewal date
    overdue.sort(
      (a, b) =>
          a.renewal.nextDate.compareTo(b.renewal.nextDate),
    );
    dueSoon.sort(
      (a, b) =>
          a.renewal.nextDate.compareTo(b.renewal.nextDate),
    );
    upcoming.sort(
      (a, b) =>
          a.renewal.nextDate.compareTo(b.renewal.nextDate),
    );

    return UpcomingPaymentsResult(
      overdue: overdue,
      dueSoon: dueSoon,
      upcoming: upcoming,
    );
  }
}
