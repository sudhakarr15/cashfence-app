import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/subscriptions/subscription_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // 🔴 REGISTER ALL ADAPTERS
  Hive.registerAdapter(BillingCycleAdapter());
  Hive.registerAdapter(SubscriptionAdapter());

  // 🔴 OPEN BOX
  await Hive.openBox<Subscription>('subscriptions');

  runApp(const CashFenceApp());
}
