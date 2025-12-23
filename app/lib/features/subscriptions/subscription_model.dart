import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'subscription_model.g.dart';

@HiveType(typeId: 0)
enum BillingCycle {
  @HiveField(0)
  monthly,

  @HiveField(1)
  yearly,
}

@HiveType(typeId: 1)
class Subscription {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double amount;

  @HiveField(3)
  BillingCycle cycle;

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  Subscription({
    String? id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.startDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Call this when editing
  void markUpdated() {
    updatedAt = DateTime.now();
  }

  DateTime get nextBillingDate {
    DateTime next = startDate;
    final now = DateTime.now();

    while (next.isBefore(now)) {
      switch (cycle) {
        case BillingCycle.monthly:
          next = DateTime(next.year, next.month + 1, next.day);
          break;
        case BillingCycle.yearly:
          next = DateTime(next.year + 1, next.month, next.day);
          break;
      }
    }
    return next;
  }

  int get daysLeft =>
      nextBillingDate.difference(DateTime.now()).inDays;
}
