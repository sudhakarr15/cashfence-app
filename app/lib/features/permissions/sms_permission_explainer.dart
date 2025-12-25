import 'package:flutter/material.dart';

class SmsPermissionExplainerScreen extends StatelessWidget {
  const SmsPermissionExplainerScreen({super.key});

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

              /// 🔹 ICON
              Center(
                child: Icon(
                  Icons.sms_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              const SizedBox(height: 32),

              /// 🔹 TITLE
              const Text(
                'Let CashFence work for you',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              /// 🔹 EXPLANATION
              const Text(
                'CashFence can automatically detect subscriptions and mobile recharges by reading transactional SMS messages.\n\n'
                '• We DO NOT read personal messages\n'
                '• We DO NOT read OTPs\n'
                '• We NEVER upload SMS to any server\n\n'
                'Everything is processed securely on your phone.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 24),

              /// 🔹 WHAT USER GETS
              const _BenefitRow(
                icon: Icons.subscriptions_outlined,
                text: 'Auto-detect subscriptions',
              ),
              const SizedBox(height: 12),
              const _BenefitRow(
                icon: Icons.phone_android,
                text: 'Track mobile recharges',
              ),
              const SizedBox(height: 12),
              const _BenefitRow(
                icon: Icons.notifications_active_outlined,
                text: 'Get renewal alerts automatically',
              ),

              const Spacer(),

              /// 🔹 ACTION BUTTONS
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // 🔜 Phase 3.1: request permission
                        Navigator.pop(context, true);
                      },
                      child: const Text('Enable SMS detection'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                    child: const Text('Maybe later'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 🔹 BENEFIT ROW
class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon,
            size: 22,
            color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15),
          ),
        ),
      ],
    );
  }
}
