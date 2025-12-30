import 'package:hive/hive.dart';

part 'reminder_sync_state.g.dart';

@HiveType(typeId: 41)
class ReminderSyncState {
  @HiveField(0)
  final int lastSyncTimestamp;

  ReminderSyncState({
    required this.lastSyncTimestamp,
  });
}
