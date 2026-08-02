// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BankAccountModelAdapter extends TypeAdapter<BankAccountModel> {
  @override
  final int typeId = 1;

  @override
  BankAccountModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BankAccountModel(
      bankName: fields[0] as String,
      accountNumber: fields[1] as String,
      accountType: fields[2] as String,
      balance: fields[3] as double,
      ifsc: fields[4] as String,
      branch: fields[5] as String,
      isPrimary: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, BankAccountModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.bankName)
      ..writeByte(1)
      ..write(obj.accountNumber)
      ..writeByte(2)
      ..write(obj.accountType)
      ..writeByte(3)
      ..write(obj.balance)
      ..writeByte(4)
      ..write(obj.ifsc)
      ..writeByte(5)
      ..write(obj.branch)
      ..writeByte(6)
      ..write(obj.isPrimary);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankAccountModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
