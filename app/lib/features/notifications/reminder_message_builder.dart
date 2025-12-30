import '../dashboard/unified_recurring_item.dart';

class ReminderMessageBuilder {
  static String buildTitle(UnifiedRecurringItem item) {
    if (item.source == UnifiedSource.detected) {
      return 'Upcoming payment';
    }
    return 'Subscription reminder';
  }

  static String buildBody(
    UnifiedRecurringItem item,
    int daysLeft,
  ) {
    final base =
        '${item.name} renews in $daysLeft day${daysLeft == 1 ? '' : 's'}';

    if (item.hasPriceChanged) {
      return '$base — amount may have changed ⚠️';
    }

    if (item.source == UnifiedSource.detected) {
      return '$base — detected automatically';
    }

    return base;
  }
}
