import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/subscriptions/subscription_model.dart';
import 'features/permissions/permission_state.dart';
import 'features/recurring_detection/recurring_item.dart';
import 'features/notifications/notification_service.dart';
import 'features/notifications/reminder_sync_state.dart';
import 'features/notifications/reminder_trigger.dart';

/// 🔹 Simple app state model (Hive-based)
@HiveType(typeId: 30)
class AppState {
  @HiveField(0)
  final bool hasCompletedOnboarding;

  AppState({required this.hasCompletedOnboarding});
}

class AppStateAdapter extends TypeAdapter<AppState> {
  @override
  final int typeId = 30;

  @override
  AppState read(BinaryReader reader) {
    return AppState(
      hasCompletedOnboarding: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, AppState obj) {
    writer.writeBool(obj.hasCompletedOnboarding);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 INIT HIVE
  await Hive.initFlutter();

  // 🔹 REGISTER ADAPTERS
  Hive.registerAdapter(BillingCycleAdapter());
  Hive.registerAdapter(SubscriptionAdapter());
  Hive.registerAdapter(PermissionStateAdapter());
  Hive.registerAdapter(AppStateAdapter());
  Hive.registerAdapter(RecurringItemAdapter());
  Hive.registerAdapter(ReminderSyncStateAdapter());

  // 🔹 OPEN BOXES (SAFE BEFORE UI)
  await Hive.openBox<Subscription>('subscriptions');
  await Hive.openBox<RecurringItem>('detected_recurring');
  await Hive.openBox<PermissionState>('permission_state');
  await Hive.openBox<ReminderSyncState>('reminder_sync');
  final appStateBox = await Hive.openBox<AppState>('app_state');

  // 🔹 CHECK ONBOARDING STATUS
  final appState = appStateBox.get(
    'state',
    defaultValue: AppState(hasCompletedOnboarding: false),
  );

  // 🔹 START APP FIRST (CRITICAL)
  runApp(
    appState!.hasCompletedOnboarding
        ? const CashFenceApp()
        : const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: OnboardingScreen(),
          ),
  );

  // 🔹 POST-FRAME TASKS (SAFE ZONE)
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await NotificationService.init();
      await ReminderTrigger.syncIfNeeded();
    } catch (e) {
      debugPrint('⚠️ Post-startup task failed: $e');
    }
  });
}
