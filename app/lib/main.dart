import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/subscriptions/subscription_model.dart';
import 'features/permissions/permission_state.dart';
import 'features/recurring_detection/recurring_item.dart';
import 'features/notifications/reminder_sync_state.dart';

/// ─────────────────────────────
/// 🔹 APP STATE (Hive)
/// ─────────────────────────────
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

  // ─────────────────────────────
  // 🔹 HIVE INIT
  // ─────────────────────────────
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(BillingCycleAdapter());
  Hive.registerAdapter(SubscriptionAdapter());
  Hive.registerAdapter(PermissionStateAdapter());
  Hive.registerAdapter(RecurringItemAdapter());
  Hive.registerAdapter(ReminderSyncStateAdapter());
  Hive.registerAdapter(AppStateAdapter());

  // Open Boxes
  await Hive.openBox<Subscription>('subscriptions');
  await Hive.openBox<RecurringItem>('detected_recurring');
  await Hive.openBox<PermissionState>('permission_state');
  await Hive.openBox<ReminderSyncState>('reminder_sync');
  final appStateBox = await Hive.openBox<AppState>('app_state');

  final appState = appStateBox.get(
    'state',
    defaultValue: AppState(hasCompletedOnboarding: false),
  );

  // ─────────────────────────────
  // 🔹 START APP
  // ─────────────────────────────
  runApp(CashFenceAppRoot(startingState: appState!));
}

class CashFenceAppRoot extends StatelessWidget {
  final AppState startingState;
  const CashFenceAppRoot({super.key, required this.startingState});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashFence',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green, // Financial app theme
      ),
      // This solves the black screen by providing a proper Navigator context
      home: startingState.hasCompletedOnboarding
          ? const CashFenceApp() 
          : const OnboardingScreen(),
    );
  }
}