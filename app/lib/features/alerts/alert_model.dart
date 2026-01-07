import 'package:hive/hive.dart';

part 'alert_model.g.dart';

@HiveType(typeId: 60)
enum AlertType {
  @HiveField(0)
  dueToday,

  @HiveField(1)
  upcoming,

  @HiveField(2)
  overdue,
}

@HiveType(typeId: 61)
class AlertModel {
  @HiveField(0)
  final String id; // stable id (subscriptionId + type)

  @HiveField(1)
  final String subscriptionId;

  @HiveField(2)
  final String subscriptionName;

  @HiveField(3)
  final AlertType type;

  @HiveField(4)
  final int daysLeft;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final bool isRead;

  AlertModel({
    required this.id,
    required this.subscriptionId,
    required this.subscriptionName,
    required this.type,
    required this.daysLeft,
    required this.createdAt,
    this.isRead = false,
  });

  // ───────── UI HELPERS ─────────

  String get title {
    switch (type) {
      case AlertType.dueToday:
        return 'Renews today';
      case AlertType.upcoming:
        return 'Upcoming renewal';
      case AlertType.overdue:
        return 'Payment overdue';
    }
  }

  String get subtitle {
    switch (type) {
      case AlertType.dueToday:
        return '$subscriptionName renews today';
      case AlertType.upcoming:
        return '$subscriptionName renews in $daysLeft days';
      case AlertType.overdue:
        return '$subscriptionName renewal is overdue';
    }
  }
}
