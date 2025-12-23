enum AlertType {
  dueToday,
  upcoming,
  overdue,
}

class AlertItem {
  final String subscriptionId;
  final String subscriptionName;
  final AlertType type;
  final int daysLeft;

  AlertItem({
    required this.subscriptionId,
    required this.subscriptionName,
    required this.type,
    required this.daysLeft,
  });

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
