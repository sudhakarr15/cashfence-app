import 'package:hive/hive.dart';

part 'permission_state.g.dart';

@HiveType(typeId: 20)
class PermissionState {
  @HiveField(0)
  final bool smsDetectionEnabled; // user intent

  @HiveField(1)
  final bool smsPermissionGranted; // Android state

  PermissionState({
    required this.smsDetectionEnabled,
    required this.smsPermissionGranted,
  });

  PermissionState copyWith({
    bool? smsDetectionEnabled,
    bool? smsPermissionGranted,
  }) {
    return PermissionState(
      smsDetectionEnabled:
          smsDetectionEnabled ?? this.smsDetectionEnabled,
      smsPermissionGranted:
          smsPermissionGranted ?? this.smsPermissionGranted,
    );
  }
}
