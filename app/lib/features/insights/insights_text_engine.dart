import 'insights_engine.dart';

class InsightsTextEngine {
  /// 🔒 SIGNATURE UNCHANGED
  static List<String> generateTextInsights(
    InsightsSummary summary,
  ) {
    final List<String> insights = [];

    if (summary.subscriptions.isEmpty ||
        summary.totalMonthlySpend <= 0) {
      return insights;
    }

    // 1️⃣ Monthly spend
    insights.add(
      'You spend ₹${summary.totalMonthlySpend.toStringAsFixed(0)} per month on subscriptions.',
    );

    // 2️⃣ Biggest subscription (already sorted)
    final biggest = summary.subscriptions.first;
    insights.add(
      '${biggest.name} is your most expensive subscription.',
    );

    // 3️⃣ Top contributors (safe & future-proof)
    final int topCount =
        summary.subscriptions.length >= 3
            ? 3
            : summary.subscriptions.length;

    double topSpend = 0;
    for (int i = 0; i < topCount; i++) {
      topSpend += summary.subscriptions[i].monthlyCost;
    }

    final double percentage =
        (topSpend / summary.totalMonthlySpend) * 100;

    insights.add(
      'Top $topCount subscriptions account for ${percentage.toStringAsFixed(0)}% of your total spend.',
    );

    return insights;
  }
}
