import '../subscriptions/subscription_model.dart';
import 'unified_recurring_item.dart';

class SubscriptionUnifier {
  /// Converts existing manual subscriptions
  /// into UnifiedRecurringItem format
  static List<UnifiedRecurringItem> fromSubscriptions(
    List<Subscription> subscriptions,
  ) {
    return subscriptions.map((sub) {
      return UnifiedRecurringItem(
        name: sub.name,
        amount: sub.amount,
        cycleDays: 30, // safe default for now
        lastDate: DateTime.now(), // placeholder
        source: UnifiedSource.manual,
        isGhost: false,
        hasPriceChanged: false,
      );
    }).toList();
  }
}
