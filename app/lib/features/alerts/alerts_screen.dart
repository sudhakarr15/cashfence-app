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

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: FutureBuilder<List<Subscription>>(
        future: SubscriptionStore().getAllSubscriptions(),
        builder: (context, snapshot) {
          final manualSubs = snapshot.data ?? [];
          final detectedItems = _loadDetectedItems();

          final upcoming =
              _buildUpcomingAlerts(manualSubs, detectedItems);
          final ghosts = _buildGhostAlerts(detectedItems);
          final priceChanges =
              _buildPriceAlerts(detectedItems);

          if (upcoming.isEmpty &&
              ghosts.isEmpty &&
              priceChanges.isEmpty) {
            return const _EmptyAlerts();
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (upcoming.isNotEmpty)
                _AlertSection(
                  title: 'Upcoming Renewals',
                  alerts: upcoming,
                ),

              if (ghosts.isNotEmpty)
                _AlertSection(
                  title: 'Possible Wastage',
                  alerts: ghosts,
                ),

              if (priceChanges.isNotEmpty)
                _AlertSection(
                  title: 'Price Changes',
                  alerts: priceChanges,
                ),
            ],
          );
        },
      ),
    );
  }

  // ───────────────── LOGIC ─────────────────

  List<RecurringItemViewModel> _loadDetectedItems() {
    final processed =
        TransactionProcessor.process(mockTransactions);
    final detected = RecurringDetector.detect(processed);

    return detected.map((expense) {
      final classified =
          BillingCycleClassifier.classify(expense);

      return RecurringItemMapper.map(
        expense: classified,
        ghost: GhostDetector.detect(classified),
        priceChange: PriceChangeDetector.detect(expense),
      );
    }).toList();
  }

  List<_AlertVM> _buildUpcomingAlerts(
    List<Subscription> subs,
    List<RecurringItemViewModel> items,
  ) {
    final alerts = <_AlertVM>[];

    /// Manual subscriptions → exact days
    for (final s in subs) {
      if (s.daysLeft <= 7) {
        alerts.add(
          _AlertVM(
            icon: Icons.calendar_today,
            title: s.name,
            message: 'Renews in ${s.daysLeft} days',
            color:
                s.daysLeft <= 3 ? Colors.red : Colors.orange,
          ),
        );
      }
    }

    /// Detected recharges → approximate
    for (final r in items.where(
        (e) => e.type == RecurringItemType.mobileRecharge)) {
      alerts.add(
        _AlertVM(
          icon: Icons.phone_android,
          title: r.title,
          message: 'Recharge expected soon',
          color: Colors.blue,
        ),
      );
    }

    return alerts;
  }

  List<_AlertVM> _buildGhostAlerts(
    List<RecurringItemViewModel> items,
  ) {
    return items
        .where((e) => e.isGhost)
        .map(
          (e) => _AlertVM(
            icon: Icons.warning_amber_rounded,
            title: e.title,
            message: 'Possibly unused recurring expense',
            color: Colors.amber,
          ),
        )
        .toList();
  }

  List<_AlertVM> _buildPriceAlerts(
    List<RecurringItemViewModel> items,
  ) {
    return items
        .where((e) => e.hasPriceChange)
        .map(
          (e) => _AlertVM(
            icon: Icons.trending_up,
            title: e.title,
            message: 'Price change detected',
            color: Colors.deepOrange,
          ),
        )
        .toList();
  }
}

/// ───────────────── UI ─────────────────

class _AlertSection extends StatelessWidget {
  final String title;
  final List<_AlertVM> alerts;

  const _AlertSection({
    required this.title,
    required this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...alerts.map((a) => _AlertCard(a)),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _AlertVM {
  final IconData icon;
  final String title;
  final String message;
  final Color color;

  _AlertVM({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });
}

class _AlertCard extends StatelessWidget {
  final _AlertVM alert;

  const _AlertCard(this.alert);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(alert.icon, color: alert.color),
        title: Text(alert.title),
        subtitle: Text(alert.message),
      ),
    );
  }
}

class _EmptyAlerts extends StatelessWidget {
  const _EmptyAlerts();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No alerts right now'),
    );
  }
}
