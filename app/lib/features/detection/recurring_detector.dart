import '../transactions/transaction_model.dart';
import 'detected_recurring_expense.dart';

class RecurringDetector {
  /// Minimum occurrences to consider something recurring
  static const int _minOccurrences = 2;

  /// Allowed day variance (important for recharges)
  static const int _dayTolerance = 3;

  static List<DetectedRecurringExpense> detect(
    List<TransactionModel> transactions,
  ) {
    final Map<String, List<TransactionModel>> groupedByMerchant = {};

    // 🔹 Group transactions by merchant
    for (final tx in transactions) {
      groupedByMerchant.putIfAbsent(tx.merchant, () => []);
      groupedByMerchant[tx.merchant]!.add(tx);
    }

    final List<DetectedRecurringExpense> results = [];

    for (final entry in groupedByMerchant.entries) {
      final merchant = entry.key;
      final txs = entry.value;

      if (txs.length < _minOccurrences) continue;

      // Sort by date
      txs.sort((a, b) => a.date.compareTo(b.date));

      // Calculate intervals
      final List<int> intervals = [];
      for (int i = 1; i < txs.length; i++) {
        intervals.add(
          txs[i].date.difference(txs[i - 1].date).inDays,
        );
      }

      if (intervals.isEmpty) continue;

      final avgInterval =
          intervals.reduce((a, b) => a + b) ~/ intervals.length;

      // 🔹 Check if intervals are consistent (with tolerance)
      final bool isRecurring = intervals.every(
        (days) => (days - avgInterval).abs() <= _dayTolerance,
      );

      if (!isRecurring) continue;

      // 🔹 Calculate average amount (allow small variance)
      final avgAmount = txs
              .map((e) => e.amount)
              .reduce((a, b) => a + b) /
          txs.length;

      results.add(
        DetectedRecurringExpense(
          merchant: merchant,
          averageAmount: avgAmount,
          occurrences: txs.map((e) => e.date).toList(),
          averageInterval: Duration(days: avgInterval),
        ),
      );
    }

    return results;
  }
}
