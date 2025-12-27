import 'package:hive/hive.dart';
import 'recurring_type.dart';

part 'recurring_item.g.dart';

@HiveType(typeId: 41)
class RecurringItem {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final int cycleDays;

  @HiveField(3)
  final DateTime lastDate;

  @HiveField(4)
  final double confidence;

  @HiveField(5)
  final RecurringType type;

  RecurringItem({
    required this.name,
    required this.amount,
    required this.cycleDays,
    required this.lastDate,
    required this.confidence,
    required this.type,
  });
}
