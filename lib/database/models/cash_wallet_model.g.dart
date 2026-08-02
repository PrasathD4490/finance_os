// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_wallet_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CashWalletModelAdapter extends TypeAdapter<CashWalletModel> {
  @override
  final int typeId = 6;

  @override
  CashWalletModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CashWalletModel(
      balance: fields[0] as double,
      lastUpdated: fields[1] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CashWalletModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.balance)
      ..writeByte(1)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CashWalletModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
