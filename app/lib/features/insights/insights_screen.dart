import 'package:flutter/material.dart';

import '../subscriptions/subscription_model.dart';
import '../subscriptions/subscription_store.dart';
import 'insights_engine.dart';
import 'insights_text_engine.dart';
import 'insights_charts.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = SubscriptionStore();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
      ),
      body: FutureBuilder<List<Subscription>>(
        future: store.getAllSubscriptions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load insights'));
          }

          final subs = snapshot.data ?? [];

          if (subs.isEmpty) {
            return const _EmptyInsights();
          }

          final summary = InsightsEngine.generateInsights(subs);
          final textInsights =
              InsightsTextEngine.generateTextInsights(summary);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔹 SMART TEXT INSIGHTS
                if (textInsights.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF3FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Insights',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final insight in textInsights)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '• $insight',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                      ],
                    ),
                  ),

                /// 🔹 SUMMARY CARDS
                Row(
                  children: [
                    _SummaryCard(
                      title: 'Monthly Spend',
                      value:
                          '₹${summary.totalMonthlySpend.toStringAsFixed(0)}',
                      icon: Icons.currency_rupee,
                    ),
                    const SizedBox(width: 12),
                    _SummaryCard(
                      title: 'Yearly Spend',
                      value:
                          '₹${summary.totalYearlySpend.toStringAsFixed(0)}',
                      icon: Icons.calendar_today,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                /// 🔹 CHARTS
                InsightsCharts(summary: summary),

                const SizedBox(height: 32),

                const Text(
                  'Where your money goes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                /// 🔹 SUBSCRIPTION BREAKDOWN
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: summary.subscriptions.length,
                  itemBuilder: (context, index) {
                    final item = summary.subscriptions[index];
                    return _InsightRow(item: item);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 🔹 EMPTY STATE
class _EmptyInsights extends StatelessWidget {
  const _EmptyInsights();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.insights_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No insights yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Add subscriptions to see detailed spending insights.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 SUMMARY CARD
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 INSIGHT ROW
class _InsightRow extends StatelessWidget {
  final SubscriptionInsight item;

  const _InsightRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.monthlyCost.toStringAsFixed(0)} / month',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            '₹${item.yearlyCost.toStringAsFixed(0)} / year',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
