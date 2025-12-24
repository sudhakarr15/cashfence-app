import 'package:flutter/material.dart';

import '../subscriptions/subscription_model.dart';
import '../subscriptions/subscription_store.dart';

import '../transactions/mock_transactions.dart';
import '../transactions/transaction_processor.dart';

import '../detection/recurring_detector.dart';
import '../detection/billing_cycle_classifier.dart';
import '../detection/ghost_detector.dart';
import '../detection/price_change_detector.dart';

import '../recurring_ui/recurring_item_mapper.dart';
import '../recurring_ui/recurring_item_view_model.dart';
import '../recurring_ui/recurring_item_type.dart';

import '../insights/insights_engine.dart';
import '../insights/insights_text_engine.dart';
import 'dashboard_engine.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = SubscriptionStore();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: FutureBuilder<List<Subscription>>(
        future: store.getAllSubscriptions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load dashboard'));
          }

          final subs = snapshot.data ?? [];

          // 🔹 Phase 5: detected recurring items (mock → real later)
          final recurringItems = _loadRecurringItems();

          final subscriptions = recurringItems
              .where((e) => e.type == RecurringItemType.subscription)
              .toList();

          final recharges = recurringItems
              .where((e) => e.type == RecurringItemType.mobileRecharge)
              .toList();

          final ghosts =
              recurringItems.where((e) => e.isGhost).toList();

          if (subs.isEmpty && recurringItems.isEmpty) {
            return const _EmptyDashboard();
          }

          final dashboardSummary =
              DashboardEngine.generateSummary(subs);
          final insightsSummary =
              InsightsEngine.generateInsights(subs);
          final textInsights =
              InsightsTextEngine.generateTextInsights(insightsSummary);

          final monthlyImpact =
              _calculateMonthlyImpact(subs, recharges);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔹 SMART INSIGHT PREVIEW
                if (textInsights.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF3FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            textInsights.first,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    _SummaryCard(
                      title: 'Monthly Impact',
                      value:
                          '₹${monthlyImpact.toStringAsFixed(0)}',
                      icon: Icons.currency_rupee,
                    ),
                    const SizedBox(width: 12),
                    _SummaryCard(
                      title: 'Active Subs',
                      value:
                          dashboardSummary.activeCount.toString(),
                      icon: Icons.list_alt,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    _SummaryCard(
                      title: 'Recharges',
                      value: recharges.length.toString(),
                      icon: Icons.phone_android,
                    ),
                    const SizedBox(width: 12),
                    _SummaryCard(
                      title: 'Ghosts',
                      value: ghosts.length.toString(),
                      icon: Icons.warning_amber_rounded,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                _InfoTile(
                  icon: Icons.notifications,
                  title: 'Alerts',
                  value:
                      dashboardSummary.alertCount.toString(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔹 Load detected intelligence
  List<RecurringItemViewModel> _loadRecurringItems() {
    final processed =
        TransactionProcessor.process(mockTransactions);

    final detected =
        RecurringDetector.detect(processed);

    return detected.map((expense) {
      final classified =
          BillingCycleClassifier.classify(expense);

      final ghost =
          GhostDetector.detect(classified);

      final priceChange =
          PriceChangeDetector.detect(expense);

      return RecurringItemMapper.map(
        expense: classified,
        ghost: ghost,
        priceChange: priceChange,
      );
    }).toList();
  }

  // 🔹 Honest monthly normalization
  double _calculateMonthlyImpact(
    List<Subscription> subs,
    List<RecurringItemViewModel> recharges,
  ) {
    double total = 0;

    // Manual subscriptions
    for (final s in subs) {
      total += s.amount;
    }

    // Recharges → normalized to 30 days
    for (final r in recharges) {
      final days = _extractDays(r.cycleLabel);
      if (days > 0) {
        total += (r.amount / days) * 30;
      }
    }

    return total;
  }

  int _extractDays(String label) {
    final match = RegExp(r'(\\d+)').firstMatch(label);
    return match != null ? int.parse(match.group(1)!) : 0;
  }
}

/// 🔹 EMPTY STATE
class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Add subscriptions to see insights'),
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
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              overflow: TextOverflow.ellipsis,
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

/// 🔹 INFO TILE
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
