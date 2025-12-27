import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'permission_store.dart';

class SmsPermissionExplainerScreen extends StatelessWidget {
  const SmsPermissionExplainerScreen({super.key});

  Future<void> _enableSmsDetection(BuildContext context) async {
    // 1️⃣ Ask Android for SMS permission
    final status = await Permission.sms.request();

    // 2️⃣ Persist user intent + system result
    await PermissionStore.setSmsDetectionEnabled(true);
    await PermissionStore.setSmsPermissionGranted(
      status.isGranted,
    );

    if (context.mounted) {
      Navigator.pop(context, status.isGranted);
    }
  }

  Future<void> _skipForNow(BuildContext context) async {
    // User explicitly declined auto detection
    await PermissionStore.setSmsDetectionEnabled(false);
    await PermissionStore.setSmsPermissionGranted(false);

    if (context.mounted) {
      Navigator.pop(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),

              Center(
                child: Icon(
                  Icons.sms_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Let CashFence work for you',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'CashFence can automatically detect subscriptions and mobile recharges '
                'by reading transactional SMS messages.\n\n'
                '• We DO NOT read personal messages\n'
                '• We DO NOT read OTPs\n'
                '• We NEVER upload SMS to any server\n\n'
                'Everything is processed securely on your phone.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _enableSmsDetection(context),
                  child: const Text('Enable SMS detection'),
                ),
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: () => _skipForNow(context),
                child: const Text('Maybe later'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
