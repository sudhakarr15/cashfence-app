import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

import '../permissions/permission_store.dart';

class NotificationPermissionHelper {
  /// Ensures notification permission is handled once (Android 13+)
  static Future<void> ensurePermission() async {
    if (!Platform.isAndroid) return;

    final status = await Permission.notification.status;

    if (status.isGranted) {
      await PermissionStore.setNotificationPermissionGranted(true);
      return;
    }

    final result = await Permission.notification.request();

    await PermissionStore.setNotificationPermissionGranted(
      result.isGranted,
    );
  }
}
