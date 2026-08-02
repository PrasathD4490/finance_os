// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_transaction_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountTransactionModelAdapter
    extends TypeAdapter<AccountTransactionModel> {
  @override
  final int typeId = 11;

  @override
  AccountTransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AccountTransactionModel(
      title: fields[0] as String,
      date: fields[1] as DateTime,
      amount: fields[2] as double,
      fromAccount: fields[3] as String,
      toAccount: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AccountTransactionModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.fromAccount)
      ..writeByte(4)
      ..write(obj.toAccount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountTransactionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
