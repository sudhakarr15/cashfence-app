import 'package:flutter/material.dart';

import '../permissions/permission_info_screen.dart';
import '../permissions/permission_tile.dart';
import '../permissions/permission_store.dart';
import '../permissions/sms_permission_explainer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _smsDetectionEnabled = false;
  bool _smsPermissionGranted = false;
  bool _notificationPermissionGranted = false;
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
      _notificationPermissionGranted =
          state.notificationPermissionGranted;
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

    // Reload stored permission state after explainer
    _loadPermissionState();
  }

  String get _smsStatusText {
    if (!_smsDetectionEnabled) {
      return 'Disabled — add subscriptions manually';
    }
    if (!_smsPermissionGranted) {
      return 'Permission required — tap to allow';
    }
    return 'Enabled — automatic detection active';
  }

  String get _notificationStatusText {
    return _notificationPermissionGranted
        ? 'Enabled — alerts will be shown'
        : 'Disabled — notifications blocked';
  }

  bool get _isSmsEnabled =>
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
            padding:
                EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            description: _smsStatusText,
            trailing: Switch(
              value: _isSmsEnabled,
              onChanged: _isSmsEnabled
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

          /// 🔹 NOTIFICATIONS (PHASE 7)
          PermissionTile(
            icon: Icons.notifications_outlined,
            title: 'Renewal reminders',
            description: _notificationStatusText,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PermissionInfoScreen(
                    title: 'Notifications',
                    icon: Icons.notifications_outlined,
                    points: [
                      'Get reminders before renewal dates',
                      'Ghost subscription alerts',
                      'No spam, fully controllable',
                    ],
                  ),
                ),
              );
            },
          ),

          const Divider(height: 32),

          /// 🔹 ABOUT SECTION
          const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
