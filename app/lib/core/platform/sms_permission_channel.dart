import 'package:flutter/services.dart';

class SmsPermissionChannel {
  static const _channel =
      MethodChannel('cashfence/sms_permission');

  static Future<bool> isPermissionGranted() async {
    final result =
        await _channel.invokeMethod<bool>('isSmsPermissionGranted');
    return result ?? false;
  }

  static Future<bool> requestPermission() async {
    final result =
        await _channel.invokeMethod<bool>('requestSmsPermission');
    return result ?? false;
  }

  /// SAFE MODE: read inbox (no saving)
  static Future<List<Map<String, dynamic>>> readSmsSafe() async {
    final List<dynamic> result =
        await _channel.invokeMethod('readSmsSafe');
    return result.cast<Map<String, dynamic>>();
  }
}
