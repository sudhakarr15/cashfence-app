import 'recurring_item_type.dart';

class RecurringItemViewModel {
  final String title;
  final double amount;
  final String cycleLabel;
  final RecurringItemType type;

  final bool isGhost;
  final String? ghostReason;

  final bool hasPriceChange;
  final String? priceChangeLabel;

  RecurringItemViewModel({
    required this.title,
    required this.amount,
    required this.cycleLabel,
    required this.type,
    required this.isGhost,
    this.ghostReason,
    required this.hasPriceChange,
    this.priceChangeLabel,
  });
}
