import 'package:flutter/material.dart';

import '../subscriptions/subscription_model.dart';
import '../subscriptions/subscription_store.dart';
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

          if (subs.isEmpty) {
            return const _EmptyDashboard();
          }

          final summary = DashboardEngine.generateSummary(subs);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                      title: 'Monthly Spend',
                      value:
                          '₹${summary.monthlySpend.toStringAsFixed(0)}',
                      icon: Icons.currency_rupee,
                    ),
                    const SizedBox(width: 12),
                    _SummaryCard(
                      title: 'Active Subs',
                      value: summary.activeCount.toString(),
                      icon: Icons.list_alt,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    _SummaryCard(
                      title: 'Next Renewal',
                      value: summary.nextRenewal != null
                          ? summary.nextRenewal!.name
                          : '—',
                      icon: Icons.calendar_today,
                    ),
                    const SizedBox(width: 12),
                    _SummaryCard(
                      title: 'Biggest Sub',
                      value: summary.biggestSubscription != null
                          ? summary.biggestSubscription!.name
                          : '—',
                      icon: Icons.trending_up,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                _InfoTile(
                  icon: Icons.notifications,
                  title: 'Alerts',
                  value: '${summary.alertCount}',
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
class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard();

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
              'No data yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Add subscriptions to see insights here.',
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
              maxLines: 1,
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
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
