import 'package:hive/hive.dart';

part 'subscription_model.g.dart';

@HiveType(typeId: 0)
class Subscription {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String cycle;

  @HiveField(3)
  final DateTime startDate;

  Subscription({
    required this.name,
    required this.amount,
    required this.cycle,
    required this.startDate,
  });

  DateTime get nextBillingDate {
    DateTime next = startDate;
    final now = DateTime.now();

    while (next.isBefore(now)) {
      if (cycle == 'Monthly') {
        next = DateTime(next.year, next.month + 1, next.day);
      } else {
        next = DateTime(next.year + 1, next.month, next.day);
      }
    }
    return next;
  }

  int get daysLeft =>
      nextBillingDate.difference(DateTime.now()).inDays;
}
