// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_transfer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BankTransferModelAdapter extends TypeAdapter<BankTransferModel> {
  @override
  final int typeId = 8;

  @override
  BankTransferModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BankTransferModel(
      from: fields[0] as String,
      to: fields[1] as String,
      amount: fields[2] as double,
      date: fields[3] as DateTime,
      note: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, BankTransferModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.from)
      ..writeByte(1)
      ..write(obj.to)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankTransferModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
