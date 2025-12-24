import 'package:flutter/material.dart';

import '../permissions/permission_info_screen.dart';
import '../permissions/permission_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          /// 🔹 PERMISSIONS SECTION
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Permissions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          PermissionTile(
            icon: Icons.sms_outlined,
            title: 'Automatic detection (coming soon)',
            description:
                'Allow SMS access to automatically detect subscriptions.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PermissionInfoScreen(
                    title: 'SMS Access',
                    icon: Icons.sms_outlined,
                    points: [
                      'We scan only transactional messages',
                      'OTP and personal messages are ignored',
                      'All processing happens on your device',
                      'You can enable or disable this anytime',
                    ],
                  ),
                ),
              );
            },
          ),

          PermissionTile(
            icon: Icons.notifications_outlined,
            title: 'Renewal reminders',
            description:
                'Get notified before subscriptions renew.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PermissionInfoScreen(
                    title: 'Notifications',
                    icon: Icons.notifications_outlined,
                    points: [
                      'Get reminders before renewal dates',
                      'Never miss an important payment',
                      'Notifications are optional',
                    ],
                  ),
                ),
              );
            },
          ),

          const Divider(height: 32),

          /// 🔹 APP INFO SECTION
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'About',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About CashFence'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'CashFence',
                applicationVersion: '1.0.0',
                applicationLegalese:
                    'CashFence helps you track and control subscriptions.',
              );
            },
          ),
        ],
      ),
    );
  }
}
