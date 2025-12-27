enum UnifiedSource {
  manual,
  detected,
}

class UnifiedRecurringItem {
  final String name;
  final double amount;
  final int cycleDays;
  final DateTime lastDate;
  final UnifiedSource source;

  /// Phase 4 signals
  final bool isGhost;
  final bool hasPriceChanged;

  UnifiedRecurringItem({
    required this.name,
    required this.amount,
    required this.cycleDays,
    required this.lastDate,
    required this.source,
    required this.isGhost,
    required this.hasPriceChanged,
  });

  DateTime get nextDate =>
      lastDate.add(Duration(days: cycleDays));
}
