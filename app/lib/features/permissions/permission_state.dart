import 'package:hive/hive.dart';

part 'permission_state.g.dart';

@HiveType(typeId: 20)
class PermissionState {
  @HiveField(0)
  final bool smsDetectionEnabled;

  PermissionState({
    required this.smsDetectionEnabled,
  });
}
