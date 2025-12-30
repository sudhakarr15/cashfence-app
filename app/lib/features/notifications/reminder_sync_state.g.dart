// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_sync_state.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReminderSyncStateAdapter extends TypeAdapter<ReminderSyncState> {
  @override
  final int typeId = 41;

  @override
  ReminderSyncState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReminderSyncState(
      lastSyncTimestamp: fields[0] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ReminderSyncState obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.lastSyncTimestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderSyncStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
