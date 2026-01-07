import 'package:hive_flutter/hive_flutter.dart';

import '../subscriptions/subscription_model.dart';
import 'alert_model.dart';

class AlertsEngine {
  static const String _boxName = 'alerts';

  /// Generate & persist alerts (idempotent)
  static Future<void> syncFromSubscriptions(
    List<Subscription> subscriptions,
  ) async {
    final box = Hive.box<AlertModel>(_boxName);

    for (final sub in subscriptions) {
      final daysLeft = sub.daysLeft;

      AlertType? type;

      if (daysLeft == 0) {
        type = AlertType.dueToday;
      } else if (daysLeft > 0 && daysLeft <= 7) {
        type = AlertType.upcoming;
      } else if (daysLeft < 0) {
        type = AlertType.overdue;
      }

      if (type == null) continue;

      final alertId = '${sub.id}-${type.name}';

      // Prevent duplicates
      if (box.containsKey(alertId)) continue;

      final alert = AlertModel(
        id: alertId,
        subscriptionId: sub.id,
        subscriptionName: sub.name,
        type: type,
        daysLeft: daysLeft,
        createdAt: DateTime.now(),
      );

      await box.put(alertId, alert);
    }
  }

  static generateAlerts(List<Subscription> subscriptions) {}
}
