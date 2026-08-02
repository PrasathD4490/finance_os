// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_report_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MonthlyReportModelAdapter extends TypeAdapter<MonthlyReportModel> {
  @override
  final int typeId = 9;

  @override
  MonthlyReportModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MonthlyReportModel(
      month: fields[0] as String,
      income: fields[1] as double,
      expense: fields[2] as double,
      investment: fields[3] as double,
      loan: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, MonthlyReportModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.month)
      ..writeByte(1)
      ..write(obj.income)
      ..writeByte(2)
      ..write(obj.expense)
      ..writeByte(3)
      ..write(obj.investment)
      ..writeByte(4)
      ..write(obj.loan);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyReportModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
