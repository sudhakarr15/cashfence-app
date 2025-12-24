import 'price_change_type.dart';

class PriceChangeResult {
  final double oldAmount;
  final double newAmount;
  final PriceChangeType type;
  final double percentageChange;

  PriceChangeResult({
    required this.oldAmount,
    required this.newAmount,
    required this.type,
    required this.percentageChange,
  });

  String get readableSummary {
    final sign = percentageChange >= 0 ? '+' : '';
    return '$sign${percentageChange.toStringAsFixed(1)}%';
  }
}
