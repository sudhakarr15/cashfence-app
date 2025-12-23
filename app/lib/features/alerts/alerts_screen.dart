import 'package:flutter/material.dart';

import '../subscriptions/subscription_model.dart';
import '../subscriptions/subscription_store.dart';
import 'alert_model.dart';
import 'alerts_engine.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = SubscriptionStore();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
      ),
      body: FutureBuilder<List<Subscription>>(
        future: store.getAllSubscriptions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load alerts'));
          }

          final subscriptions = snapshot.data ?? [];
          final alerts = AlertsEngine.generateAlerts(subscriptions);

          if (alerts.isEmpty) {
            return const _EmptyAlertsState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return _AlertCard(alert: alert);
            },
          );
        },
      ),
    );
  }
}

/// 🔹 EMPTY STATE
class _EmptyAlertsState extends StatelessWidget {
  const _EmptyAlertsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No alerts right now',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You’re all caught up. Upcoming renewals and overdue subscriptions will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 ALERT CARD
class _AlertCard extends StatelessWidget {
  final AlertItem alert;

  const _AlertCard({required this.alert});

  Color get _color {
    switch (alert.type) {
      case AlertType.dueToday:
        return Colors.red;
      case AlertType.overdue:
        return Colors.deepOrange;
      case AlertType.upcoming:
        return Colors.orange;
    }
  }

  IconData get _icon {
    switch (alert.type) {
      case AlertType.dueToday:
        return Icons.today;
      case AlertType.overdue:
        return Icons.warning_amber_rounded;
      case AlertType.upcoming:
        return Icons.schedule;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          /// STATUS BAR
          Container(
            width: 6,
            height: 56,
            decoration: BoxDecoration(
              color: _color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(width: 16),

          /// CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.subtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),
          Icon(_icon, color: _color),
        ],
      ),
    );
  }
}
