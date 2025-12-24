class DetectedRecurringExpense {
  final String merchant;
  final double averageAmount;
  final List<DateTime> occurrences;
  final Duration averageInterval;

  DetectedRecurringExpense({
    required this.merchant,
    required this.averageAmount,
    required this.occurrences,
    required this.averageInterval,
  });

  int get occurrenceCount => occurrences.length;

  @override
  String toString() {
    return 'RecurringExpense($merchant, ₹${averageAmount.toStringAsFixed(0)}, every ~${averageInterval.inDays} days)';
  }
}
