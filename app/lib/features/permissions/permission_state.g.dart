// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_state.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PermissionStateAdapter extends TypeAdapter<PermissionState> {
  @override
  final int typeId = 20;

  @override
  PermissionState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PermissionState(
      smsDetectionEnabled: fields[0] as bool,
      smsPermissionGranted: fields[1] as bool,
      notificationPermissionGranted: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PermissionState obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.smsDetectionEnabled)
      ..writeByte(1)
      ..write(obj.smsPermissionGranted)
      ..writeByte(2)
      ..write(obj.notificationPermissionGranted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PermissionStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
