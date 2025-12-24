import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/subscriptions/subscription_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 INIT HIVE
  await Hive.initFlutter();

  // 🔹 REGISTER ALL ADAPTERS
  Hive.registerAdapter(BillingCycleAdapter());
  Hive.registerAdapter(SubscriptionAdapter());

  // 🔹 OPEN BOXES
  await Hive.openBox<Subscription>('subscriptions');

  // 🔹 CHECK ONBOARDING STATUS
  final prefs = await SharedPreferences.getInstance();
  final bool hasCompletedOnboarding =
      prefs.getBool('hasCompletedOnboarding') ?? false;

  // 🔹 START APP
  runApp(
    hasCompletedOnboarding
        ? const CashFenceApp()
        : const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: OnboardingScreen(),
          ),
  );
}
