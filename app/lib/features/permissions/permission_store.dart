import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'permission_state.dart';

class PermissionStore {
  static const _boxName = 'permissions';
  static const _key = 'sms_permission';

  static const MethodChannel _channel =
      MethodChannel('cashfence/permissions');

  // ─────────────────────────────────────────
  // HIVE (User Intent)
  // ─────────────────────────────────────────

  Future<Box<PermissionState>> _openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<PermissionState>(_boxName);
    }
    return Hive.box<PermissionState>(_boxName);
  }

  /// Has user agreed in UI?
  Future<bool> isUserConsentGiven() async {
    final box = await _openBox();
    final state = box.get(_key);
    return state?.smsDetectionEnabled ?? false;
  }

  /// Save user choice
  Future<void> setUserConsent(bool enabled) async {
    final box = await _openBox();
    await box.put(
      _key,
      PermissionState(smsDetectionEnabled: enabled),
    );
  }

  // ─────────────────────────────────────────
  // ANDROID (System Permission)
  // ─────────────────────────────────────────

  /// granted / denied / never_asked / unknown
  Future<String> getSystemPermissionStatus() async {
    try {
      final status = await _channel
          .invokeMethod<String>('checkSmsPermission');
      return status ?? 'unknown';
    } catch (_) {
      return 'unknown';
    }
  }

  // ─────────────────────────────────────────
  // FINAL DECISION
  // ─────────────────────────────────────────

  /// SMS detection can run ONLY if:
  /// 1️⃣ User consent is given
  /// 2️⃣ System permission is granted
  Future<bool> canReadSms() async {
    final consent = await isUserConsentGiven();
    if (!consent) return false;

    final systemStatus = await getSystemPermissionStatus();
    return systemStatus == 'granted';
  }
}
