import 'billing_cycle_type.dart';
import 'classified_recurring_expense.dart';
import 'detected_recurring_expense.dart';

class BillingCycleClassifier {
  /// Tolerances (in days)
  static const int _monthlyMin = 26;
  static const int _monthlyMax = 34;

  static const int _yearlyMin = 350;
  static const int _yearlyMax = 380;

  static ClassifiedRecurringExpense classify(
    DetectedRecurringExpense expense,
  ) {
    final days = expense.averageInterval.inDays;

    // 🔹 Monthly subscriptions (Netflix, Spotify)
    if (days >= _monthlyMin && days <= _monthlyMax) {
      return ClassifiedRecurringExpense(
        base: expense,
        cycleType: BillingCycleType.monthly,
        averageCycleDays: days,
      );
    }

    // 🔹 Yearly subscriptions (Prime, Domains)
    if (days >= _yearlyMin && days <= _yearlyMax) {
      return ClassifiedRecurringExpense(
        base: expense,
        cycleType: BillingCycleType.yearly,
        averageCycleDays: days,
      );
    }

    // 🔹 Long-cycle recharges (56, 70, 84 days)
    if (days >= 45 && days <= 120) {
      return ClassifiedRecurringExpense(
        base: expense,
        cycleType: BillingCycleType.rechargeLongCycle,
        averageCycleDays: days,
      );
    }

    // 🔹 Variable recharges (25, 28, odd cycles)
    if (days >= 20 && days < 45) {
      return ClassifiedRecurringExpense(
        base: expense,
        cycleType: BillingCycleType.rechargeVariable,
        averageCycleDays: days,
      );
    }

    // 🔹 Fallback
    return ClassifiedRecurringExpense(
      base: expense,
      cycleType: BillingCycleType.unknown,
      averageCycleDays: days,
    );
  }
}
