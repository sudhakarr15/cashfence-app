import 'classified_recurring_expense.dart';
import 'billing_cycle_type.dart';
import 'ghost_expense_result.dart';
import 'ghost_reason.dart';

class GhostDetector {
  /// Conservative thresholds (days)
  static const int _monthlyGhostThreshold = 60;
  static const int _rechargeGhostThreshold = 45;
  static const int _yearlyGhostThreshold = 400;

  /// Heuristic to identify data add-ons:
  /// - very small average amount
  /// - few occurrences
  /// - irregular/short cycles
  ///
  /// These must NEVER be ghosted.
  static bool _isLikelyDataAddon(ClassifiedRecurringExpense expense) {
    final avgAmount = expense.base.averageAmount;
    final count = expense.base.occurrenceCount;
    final days = expense.averageCycleDays;

    final bool smallAmount = avgAmount <= 99; // ₹9/₹19/₹49/₹99 etc.
    final bool fewOccurrences = count <= 2;
    final bool shortOrIrregular = days < 20 || days > 120;

    return smallAmount && fewOccurrences || shortOrIrregular && smallAmount;
  }

  static GhostExpenseResult? detect(
    ClassifiedRecurringExpense expense,
  ) {
    // 🔒 HARD GUARD: never ghost data add-ons
    if (_isLikelyDataAddon(expense)) return null;

    final occurrences = expense.base.occurrences;
    if (occurrences.isEmpty) return null;

    final now = DateTime.now();
    final lastCharge = occurrences.last;
    final daysSinceLast = now.difference(lastCharge).inDays;

    switch (expense.cycleType) {
      case BillingCycleType.monthly:
        if (daysSinceLast > _monthlyGhostThreshold) {
          return GhostExpenseResult(
            reason: GhostReason.noRecentOccurrence,
            daysSinceLastCharge: daysSinceLast,
          );
        }
        break;

      case BillingCycleType.rechargeVariable:
      case BillingCycleType.rechargeLongCycle:
        if (daysSinceLast > _rechargeGhostThreshold) {
          return GhostExpenseResult(
            reason: GhostReason.forgottenRecharge,
            daysSinceLastCharge: daysSinceLast,
          );
        }
        break;

      case BillingCycleType.yearly:
        if (daysSinceLast > _yearlyGhostThreshold) {
          return GhostExpenseResult(
            reason: GhostReason.longIntervalNoUse,
            daysSinceLastCharge: daysSinceLast,
          );
        }
        break;

      case BillingCycleType.unknown:
        return null;
    }

    return null;
  }
}
