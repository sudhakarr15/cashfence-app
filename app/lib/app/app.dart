import 'package:flutter/material.dart';
import 'package:cashfence/core/theme/app_theme.dart';
import 'home_shell.dart';

class CashFenceApp extends StatelessWidget {
  const CashFenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashFence',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeShell(),
    );
  }
}
