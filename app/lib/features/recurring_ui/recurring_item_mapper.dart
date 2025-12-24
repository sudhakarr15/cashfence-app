import '../detection/classified_recurring_expense.dart';
import '../detection/billing_cycle_type.dart';
import '../detection/ghost_expense_result.dart';
import '../detection/price_change_result.dart';

import 'recurring_item_type.dart';
import 'recurring_item_view_model.dart';

class RecurringItemMapper {
  static RecurringItemViewModel map({
    required ClassifiedRecurringExpense expense,
    GhostExpenseResult? ghost,
    PriceChangeResult? priceChange,
  }) {
    final itemType = _resolveType(expense);

    return RecurringItemViewModel(
      title: expense.base.merchant,
      amount: expense.base.averageAmount,
      cycleLabel: expense.readableCycle,
      type: itemType,

      isGhost: ghost != null,
      ghostReason: ghost?.readableReason,

      hasPriceChange: priceChange != null,
      priceChangeLabel: priceChange?.readableSummary,
    );
  }

  static RecurringItemType _resolveType(
    ClassifiedRecurringExpense expense,
  ) {
    switch (expense.cycleType) {
      case BillingCycleType.monthly:
      case BillingCycleType.yearly:
        return RecurringItemType.subscription;

      case BillingCycleType.rechargeVariable:
      case BillingCycleType.rechargeLongCycle:
        return RecurringItemType.mobileRecharge;

      case BillingCycleType.unknown:
        return RecurringItemType.dataAddon;
    }
  }
}
