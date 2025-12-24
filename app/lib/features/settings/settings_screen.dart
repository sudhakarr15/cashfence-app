import 'package:flutter/material.dart';

import '../permissions/permission_info_screen.dart';
import '../permissions/permission_tile.dart';
import '../permissions/permission_store.dart';
import '../permissions/sms_permission_explainer.dart';
import '../../core/platform/sms_permission_channel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PermissionStore _permissionStore = PermissionStore();

  bool _userConsent = false;
  bool _systemPermissionGranted = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPermissionState();
  }

  Future<void> _loadPermissionState() async {
    final consent = await _permissionStore.isUserConsentGiven();
    final systemGranted =
        await SmsPermissionChannel.isPermissionGranted();

    setState(() {
      _userConsent = consent;
      _systemPermissionGranted = systemGranted;
      _loading = false;
    });
  }

  Future<void> _enableSmsDetection() async {
    /// STEP 1: Show explainer → get user consent
    final accepted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const SmsPermissionExplainerScreen(),
      ),
    );

    if (accepted != true) return;

    /// STEP 2: Ask Android for permission
    final granted =
        await SmsPermissionChannel.requestPermission();

    if (!granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SMS permission not granted'),
        ),
      );
      return;
    }

    /// STEP 3: Persist consent
    await _permissionStore.setUserConsent(true);

    setState(() {
      _userConsent = true;
      _systemPermissionGranted = true;
    });
  }

  String get _statusText {
    if (!_userConsent) {
      return 'Disabled — add subscriptions manually';
    }
    if (!_systemPermissionGranted) {
      return 'Permission required — tap to allow';
    }
    return 'Enabled — automatic detection active';
  }

  bool get _isEnabled =>
      _userConsent && _systemPermissionGranted;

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

          /// 🔹 NOTIFICATIONS (PHASE 5)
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
