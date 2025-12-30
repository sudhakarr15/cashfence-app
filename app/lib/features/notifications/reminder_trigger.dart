import 'package:hive_flutter/hive_flutter.dart';

import '../dashboard/unified_recurring_provider.dart';
import 'auto_reminder_engine.dart';
import 'notification_service.dart';
import 'reminder_sync_state.dart';

class ReminderTrigger {
  static const String _boxName = 'reminder_sync';

  /// 🔁 Full resync (safe to call anytime)
  static Future<void> syncIfNeeded() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    final box = await Hive.openBox<ReminderSyncState>(_boxName);
    final lastState = box.get('state');

    // ⏳ Debounce: once per 24h
    if (lastState != null &&
        now - lastState.lastSyncTimestamp <
            const Duration(hours: 24).inMilliseconds) {
      return;
    }

    // ❌ Cancel all existing reminders
    await NotificationService.cancelAll();

    // ✅ Provider builds unified list internally
    final unifiedItems = UnifiedRecurringProvider.build();

    // 🔔 Schedule fresh reminders
    await AutoReminderEngine.scheduleAll(unifiedItems);

    // 💾 Save sync timestamp
    await box.put(
      'state',
      ReminderSyncState(
        lastSyncTimestamp: now,
      ),
    );
  }
}
