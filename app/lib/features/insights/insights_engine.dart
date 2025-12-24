import '../subscriptions/subscription_model.dart';

class SubscriptionInsight {
  final String id;
  final String name;
  final double monthlyCost;
  final double yearlyCost;

  SubscriptionInsight({
    required this.id,
    required this.name,
    required this.monthlyCost,
    required this.yearlyCost,
  });
}

class InsightsSummary {
  final double totalMonthlySpend;
  final double totalYearlySpend;
  final List<SubscriptionInsight> subscriptions;

  InsightsSummary({
    required this.totalMonthlySpend,
    required this.totalYearlySpend,
    required this.subscriptions,
  });
}

class InsightsEngine {
  static InsightsSummary generateInsights(
    List<Subscription> subscriptions,
  ) {
    final List<SubscriptionInsight> insights = [];

    double monthlyTotal = 0;
    double yearlyTotal = 0;

    for (final sub in subscriptions) {
      final double monthlyCost =
          sub.cycle == BillingCycle.monthly
              ? sub.amount
              : sub.amount / 12;

      final double yearlyCost =
          sub.cycle == BillingCycle.yearly
              ? sub.amount
              : sub.amount * 12;

      monthlyTotal += monthlyCost;
      yearlyTotal += yearlyCost;

      insights.add(
        SubscriptionInsight(
          id: sub.id,
          name: sub.name,
          monthlyCost: monthlyCost,
          yearlyCost: yearlyCost,
        ),
      );
    }

    // 🔽 Sort by highest monthly cost
    insights.sort(
      (a, b) => b.monthlyCost.compareTo(a.monthlyCost),
    );

    return InsightsSummary(
      totalMonthlySpend: monthlyTotal,
      totalYearlySpend: yearlyTotal,
      subscriptions: insights,
    );
  }
}
