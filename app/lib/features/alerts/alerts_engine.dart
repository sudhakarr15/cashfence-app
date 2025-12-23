import '../subscriptions/subscription_model.dart';
import 'alert_model.dart';

class AlertsEngine {
  /// Generate alerts from subscriptions
  static List<AlertItem> generateAlerts(
    List<Subscription> subscriptions,
  ) {
    final List<AlertItem> alerts = [];

    for (final sub in subscriptions) {
      final int daysLeft = sub.daysLeft;

      if (daysLeft == 0) {
        alerts.add(
          AlertItem(
            subscriptionId: sub.id,
            subscriptionName: sub.name,
            type: AlertType.dueToday,
            daysLeft: daysLeft,
          ),
        );
      } else if (daysLeft > 0 && daysLeft <= 7) {
        alerts.add(
          AlertItem(
            subscriptionId: sub.id,
            subscriptionName: sub.name,
            type: AlertType.upcoming,
            daysLeft: daysLeft,
          ),
        );
      } else if (daysLeft < 0) {
        alerts.add(
          AlertItem(
            subscriptionId: sub.id,
            subscriptionName: sub.name,
            type: AlertType.overdue,
            daysLeft: daysLeft,
          ),
        );
      }
    }

    // 🔽 Sort alerts by urgency
    alerts.sort((a, b) {
      // Due today first, then overdue, then upcoming
      int priority(AlertType type) {
        switch (type) {
          case AlertType.dueToday:
            return 0;
          case AlertType.overdue:
            return 1;
          case AlertType.upcoming:
            return 2;
        }
      }

      return priority(a.type).compareTo(priority(b.type));
    });

    return alerts;
  }
}
