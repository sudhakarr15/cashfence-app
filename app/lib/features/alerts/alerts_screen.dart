import 'package:flutter/material.dart';
import '../subscriptions/subscription_store.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  Color _alertColor(int daysLeft) {
    if (daysLeft <= 3) return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final alerts = SubscriptionStore.getUpcomingAlerts();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
      ),
      body: alerts.isEmpty
          ? const Center(
              child: Text('No upcoming renewals 🎉'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert = alerts[index];
                final daysLeft = alert['daysLeft'] as int;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber_rounded,
                      color: _alertColor(daysLeft),
                    ),
                    title: Text(alert['name']),
                    subtitle: Text(
                      'Renews in $daysLeft days',
                      style: TextStyle(
                        color: _alertColor(daysLeft),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
