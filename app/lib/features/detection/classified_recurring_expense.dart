import 'billing_cycle_type.dart';
import 'detected_recurring_expense.dart';

class ClassifiedRecurringExpense {
  final DetectedRecurringExpense base;
  final BillingCycleType cycleType;
  final int averageCycleDays;

  ClassifiedRecurringExpense({
    required this.base,
    required this.cycleType,
    required this.averageCycleDays,
  });

  String get readableCycle {
    switch (cycleType) {
      case BillingCycleType.monthly:
        return 'Monthly';
      case BillingCycleType.yearly:
        return 'Yearly';
      case BillingCycleType.rechargeLongCycle:
        return 'Recharge (~$averageCycleDays days)';
      case BillingCycleType.rechargeVariable:
        return 'Recharge (variable)';
      default:
        return 'Unknown';
    }
  }
}
