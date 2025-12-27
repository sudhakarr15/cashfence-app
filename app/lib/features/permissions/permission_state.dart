import 'package:hive/hive.dart';

part 'permission_state.g.dart';

@HiveType(typeId: 20)
class PermissionState {
  /// 🔹 User intent (explainer accepted)
  @HiveField(0)
  final bool smsDetectionEnabled;

  /// 🔹 Android READ_SMS permission state
  @HiveField(1)
  final bool smsPermissionGranted;

  /// 🔹 Android POST_NOTIFICATIONS permission state
  @HiveField(2)
  final bool notificationPermissionGranted;

  const PermissionState({
    required this.smsDetectionEnabled,
    required this.smsPermissionGranted,
    required this.notificationPermissionGranted,
  });

  PermissionState copyWith({
    bool? smsDetectionEnabled,
    bool? smsPermissionGranted,
    bool? notificationPermissionGranted,
  }) {
    return PermissionState(
      smsDetectionEnabled:
          smsDetectionEnabled ?? this.smsDetectionEnabled,
      smsPermissionGranted:
          smsPermissionGranted ?? this.smsPermissionGranted,
      notificationPermissionGranted:
          notificationPermissionGranted ??
              this.notificationPermissionGranted,
    );
  }
}
