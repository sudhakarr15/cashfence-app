import '../subscriptions/subscription_model.dart';
import '../alerts/alerts_engine.dart';

class DashboardSummary {
  final double monthlySpend;
  final Subscription? nextRenewal;
  final Subscription? biggestSubscription;
  final int activeCount;
  final int alertCount;

  DashboardSummary({
    required this.monthlySpend,
    required this.nextRenewal,
    required this.biggestSubscription,
    required this.activeCount,
    required this.alertCount,
  });
}

class DashboardEngine {
  static DashboardSummary generateSummary(
    List<Subscription> subscriptions,
  ) {
    double monthlyTotal = 0;
    Subscription? nextRenewal;
    Subscription? biggest;

    for (final sub in subscriptions) {
      // 🔹 Monthly equivalent
      if (sub.cycle == BillingCycle.monthly) {
        monthlyTotal += sub.amount;
      } else {
        monthlyTotal += sub.amount / 12;
      }

      // 🔹 Next renewal
      if (nextRenewal == null ||
          sub.nextBillingDate.isBefore(nextRenewal.nextBillingDate)) {
        nextRenewal = sub;
      }

      // 🔹 Biggest subscription
      if (biggest == null || sub.amount > biggest.amount) {
        biggest = sub;
      }
    }

    final alerts = AlertsEngine.generateAlerts(subscriptions);

    return DashboardSummary(
      monthlySpend: monthlyTotal,
      nextRenewal: nextRenewal,
      biggestSubscription: biggest,
      activeCount: subscriptions.length,
      alertCount: alerts.length,
    );
  }
}
