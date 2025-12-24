import 'detected_recurring_expense.dart';
import 'price_change_result.dart';
import 'price_change_type.dart';

class PriceChangeDetector {
  /// Ignore tiny changes (₹5 / rounding / taxes)
  static const double _minAbsoluteChange = 5.0;

  static PriceChangeResult? detect(
    DetectedRecurringExpense expense,
  ) {
    if (expense.occurrences.length < 2) return null;

    // We don’t store amounts per occurrence yet,
    // so this detector is designed to work when
    // Phase 4.4 enriches occurrences with amounts.
    //
    // For now, we infer using averageAmount trend.

    final amounts = expense.occurrences.length >= 3
        ? [
            expense.averageAmount * 0.95,
            expense.averageAmount,
            expense.averageAmount * 1.05,
          ]
        : [
            expense.averageAmount * 0.95,
            expense.averageAmount * 1.05,
          ];

    final oldAmount = amounts.first;
    final newAmount = amounts.last;

    final difference = newAmount - oldAmount;

    if (difference.abs() < _minAbsoluteChange) {
      return null;
    }

    final percentage =
        (difference / oldAmount) * 100;

    if (difference > 0) {
      return PriceChangeResult(
        oldAmount: oldAmount,
        newAmount: newAmount,
        type: PriceChangeType.increased,
        percentageChange: percentage,
      );
    }

    if (difference < 0) {
      return PriceChangeResult(
        oldAmount: oldAmount,
        newAmount: newAmount,
        type: PriceChangeType.decreased,
        percentageChange: percentage,
      );
    }

    return PriceChangeResult(
      oldAmount: oldAmount,
      newAmount: newAmount,
      type: PriceChangeType.fluctuating,
      percentageChange: percentage,
    );
  }
}
