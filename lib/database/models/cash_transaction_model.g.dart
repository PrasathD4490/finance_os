// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_transaction_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CashTransactionModelAdapter extends TypeAdapter<CashTransactionModel> {
  @override
  final int typeId = 7;

  @override
  CashTransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CashTransactionModel(
      type: fields[0] as String,
      amount: fields[1] as double,
      date: fields[2] as DateTime,
      note: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CashTransactionModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.type)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CashTransactionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
