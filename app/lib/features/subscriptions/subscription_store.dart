import 'package:hive/hive.dart';
import 'subscription_model.dart';

class SubscriptionStore {
  static final Box<Subscription> _box =
      Hive.box<Subscription>('subscriptions');

  static List<Subscription> get subscriptions =>
      _box.values.toList();

  static void add(Subscription sub) {
    _box.add(sub);
  }

  static double getMonthlyTotal() {
    double total = 0;

    for (final sub in subscriptions) {
      if (sub.cycle == 'Monthly') {
        total += sub.amount;
      } else {
        total += sub.amount / 12;
      }
    }
    return total;
  }

  static List<Map<String, dynamic>> getUpcomingAlerts() {
    return subscriptions
        .where((s) => s.daysLeft <= 7)
        .map((s) => {
              'name': s.name,
              'daysLeft': s.daysLeft,
            })
        .toList();
  }
}
