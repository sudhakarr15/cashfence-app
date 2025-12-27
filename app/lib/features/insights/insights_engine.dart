import '../subscriptions/subscription_model.dart';
import '../dashboard/subscription_unifier.dart';
import '../dashboard/unified_recurring_item.dart';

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
  /// 🔒 SIGNATURE UNCHANGED
  static InsightsSummary generateInsights(
    List<Subscription> subscriptions,
  ) {
    // 🔁 Phase 5.1.3: unify manual subscriptions internally
    final List<UnifiedRecurringItem> unifiedItems =
        SubscriptionUnifier.fromSubscriptions(subscriptions);

    final List<SubscriptionInsight> insights = [];

    double monthlyTotal = 0;
    double yearlyTotal = 0;

    for (final item in unifiedItems) {
      // Normalize cost based on cycle days
      final double monthlyCost =
          (item.amount * 30) / item.cycleDays;

      final double yearlyCost = monthlyCost * 12;

      monthlyTotal += monthlyCost;
      yearlyTotal += yearlyCost;

      insights.add(
        SubscriptionInsight(
          id: item.name, // stable key for now
          name: item.name,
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
