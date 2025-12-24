import 'recurring_type.dart';

class RecurringItem {
  final String name;
  final RecurringType type;
  final double amount;
  final int cycleDays;
  final DateTime lastDate;
  final double confidence; // 0.0 → 1.0

  RecurringItem({
    required this.name,
    required this.type,
    required this.amount,
    required this.cycleDays,
    required this.lastDate,
    required this.confidence,
  });
}
