// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecurringItemAdapter extends TypeAdapter<RecurringItem> {
  @override
  final int typeId = 41;

  @override
  RecurringItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecurringItem(
      name: fields[0] as String,
      amount: fields[1] as double,
      cycleDays: fields[2] as int,
      lastDate: fields[3] as DateTime,
      confidence: fields[4] as double,
      type: fields[5] as RecurringType,
    );
  }

  @override
  void write(BinaryWriter writer, RecurringItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.cycleDays)
      ..writeByte(3)
      ..write(obj.lastDate)
      ..writeByte(4)
      ..write(obj.confidence)
      ..writeByte(5)
      ..write(obj.type);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecurringItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
