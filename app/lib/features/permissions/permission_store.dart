import 'package:hive_flutter/hive_flutter.dart';
import 'permission_state.dart';

class PermissionStore {
  static const String _boxName = 'permission_state';
  static const String _key = 'state';

  /// 🔹 Read current permission state
  static PermissionState getState() {
    if (!Hive.isBoxOpen(_boxName)) {
      return const PermissionState(
        smsDetectionEnabled: false,
        smsPermissionGranted: false,
        notificationPermissionGranted: false,
      );
    }

    final box = Hive.box<PermissionState>(_boxName);

    return box.get(
      _key,
      defaultValue: const PermissionState(
        smsDetectionEnabled: false,
        smsPermissionGranted: false,
        notificationPermissionGranted: false,
      ),
    )!;
  }

  /// 🔹 Save full state (internal use)
  static Future<void> saveState(
    PermissionState state,
  ) async {
    final box = await Hive.openBox<PermissionState>(_boxName);
    await box.put(_key, state);
  }

  /// 🔹 User toggled "Enable auto detection"
  static Future<void> setSmsDetectionEnabled(
    bool enabled,
  ) async {
    final current = getState();
    await saveState(
      current.copyWith(
        smsDetectionEnabled: enabled,
      ),
    );
  }

  /// 🔹 Called ONLY after Android SMS permission result
  static Future<void> setSmsPermissionGranted(
    bool granted,
  ) async {
    final current = getState();
    await saveState(
      current.copyWith(
        smsPermissionGranted: granted,
      ),
    );
  }

  /// 🔹 Called after Android notification permission result
  static Future<void> setNotificationPermissionGranted(
    bool granted,
  ) async {
    final current = getState();
    await saveState(
      current.copyWith(
        notificationPermissionGranted: granted,
      ),
    );
  }

  /// ✅ Unified update (used by permission explainer flows)
  static Future<void> update({
    required bool smsDetectionEnabled,
    required bool smsPermissionGranted,
    required bool notificationPermissionGranted,
  }) async {
    await saveState(
      PermissionState(
        smsDetectionEnabled: smsDetectionEnabled,
        smsPermissionGranted: smsPermissionGranted,
        notificationPermissionGranted:
            notificationPermissionGranted,
      ),
    );
  }
}
