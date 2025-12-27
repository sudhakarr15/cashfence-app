import 'package:hive_flutter/hive_flutter.dart';
import 'permission_state.dart';

class PermissionStore {
  static const String _boxName = 'permission_state';
  static const String _key = 'state';

  /// 🔹 Read current permission state
  static PermissionState getState() {
    if (!Hive.isBoxOpen(_boxName)) {
      return PermissionState(
        smsDetectionEnabled: false,
        smsPermissionGranted: false,
      );
    }

    final box = Hive.box<PermissionState>(_boxName);

    return box.get(
      _key,
      defaultValue: PermissionState(
        smsDetectionEnabled: false,
        smsPermissionGranted: false,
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

  /// 🔹 Called ONLY after Android permission result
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

  /// ✅ NEW: Unified update (used by permission explainer)
  static Future<void> update({
    required bool smsDetectionEnabled,
    required bool smsPermissionGranted,
  }) async {
    await saveState(
      PermissionState(
        smsDetectionEnabled: smsDetectionEnabled,
        smsPermissionGranted: smsPermissionGranted,
      ),
    );
  }
}
