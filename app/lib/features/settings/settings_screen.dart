import 'package:flutter/material.dart';

import '../permissions/permission_info_screen.dart';
import '../permissions/permission_tile.dart';
import '../permissions/permission_store.dart';
import '../permissions/sms_permission_explainer.dart';
import '../notifications/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _smsDetectionEnabled = false;
  bool _smsPermissionGranted = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPermissionState();
  }

  void _loadPermissionState() {
    final state = PermissionStore.getState();

    setState(() {
      _smsDetectionEnabled = state.smsDetectionEnabled;
      _smsPermissionGranted = state.smsPermissionGranted;
      _loading = false;
    });
  }

  Future<void> _enableSmsDetection() async {
    final accepted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const SmsPermissionExplainerScreen(),
      ),
    );

    if (accepted != true) return;

    _loadPermissionState();
  }

  String get _statusText {
    if (!_smsDetectionEnabled) {
      return 'Disabled — add subscriptions manually';
    }
    if (!_smsPermissionGranted) {
      return 'Permission required — tap to allow';
    }
    return 'Enabled — automatic detection active';
  }

  bool get _isEnabled =>
      _smsDetectionEnabled && _smsPermissionGranted;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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

          /// 🔹 SMS DETECTION
          PermissionTile(
            icon: Icons.sms_outlined,
            title: 'Automatic detection',
            description: _statusText,
            trailing: Switch(
              value: _isEnabled,
              onChanged: _isEnabled
                  ? null
                  : (_) => _enableSmsDetection(),
            ),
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
                      'You stay in full control',
                    ],
                  ),
                ),
              );
            },
          ),

          /// 🔹 NOTIFICATIONS INFO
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

          /// 🧪 TEMPORARY TEST BUTTON (PHASE 7)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.notifications_active),
              label: const Text('Test notification'),
              onPressed: () async {
                await NotificationService.showTestNotification();
              },
            ),
          ),

          const Divider(height: 32),

          /// 🔹 ABOUT SECTION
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
