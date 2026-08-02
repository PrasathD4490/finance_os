// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LoanModelAdapter extends TypeAdapter<LoanModel> {
  @override
  final int typeId = 0;

  @override
  LoanModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanModel(
      loanName: fields[0] as String,
      loanType: fields[1] as String,
      lenderName: fields[2] as String,
      status: fields[3] as String,
      principalAmount: fields[4] as double,
      interestRate: fields[5] as double,
      tenureMonths: fields[6] as int,
      processingFee: fields[7] as double,
      gst: fields[8] as double,
      insurance: fields[9] as double,
      documentationCharges: fields[10] as double,
      otherCharges: fields[11] as double,
      chargesIncluded: fields[12] as bool,
      emi: fields[13] as double,
      totalCharges: fields[14] as double,
      totalInterest: fields[15] as double,
      totalRepayment: fields[16] as double,
      startDate: fields[17] as DateTime,
      emiDueDay: fields[18] as int,
      nextEmiDate: fields[19] as DateTime,
      lastEmiPaidDate: fields[20] as DateTime?,
      principalPaid: fields[21] as double,
      interestPaid: fields[22] as double,
      outstandingPrincipal: fields[23] as double,
      outstandingAmount: fields[24] as double,
      remainingMonths: fields[25] as int,
      description: fields[26] as String,
      paymentHistory: (fields[27] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, LoanModel obj) {
    writer
      ..writeByte(28)
      ..writeByte(0)
      ..write(obj.loanName)
      ..writeByte(1)
      ..write(obj.loanType)
      ..writeByte(2)
      ..write(obj.lenderName)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.principalAmount)
      ..writeByte(5)
      ..write(obj.interestRate)
      ..writeByte(6)
      ..write(obj.tenureMonths)
      ..writeByte(7)
      ..write(obj.processingFee)
      ..writeByte(8)
      ..write(obj.gst)
      ..writeByte(9)
      ..write(obj.insurance)
      ..writeByte(10)
      ..write(obj.documentationCharges)
      ..writeByte(11)
      ..write(obj.otherCharges)
      ..writeByte(12)
      ..write(obj.chargesIncluded)
      ..writeByte(13)
      ..write(obj.emi)
      ..writeByte(14)
      ..write(obj.totalCharges)
      ..writeByte(15)
      ..write(obj.totalInterest)
      ..writeByte(16)
      ..write(obj.totalRepayment)
      ..writeByte(17)
      ..write(obj.startDate)
      ..writeByte(18)
      ..write(obj.emiDueDay)
      ..writeByte(19)
      ..write(obj.nextEmiDate)
      ..writeByte(20)
      ..write(obj.lastEmiPaidDate)
      ..writeByte(21)
      ..write(obj.principalPaid)
      ..writeByte(22)
      ..write(obj.interestPaid)
      ..writeByte(23)
      ..write(obj.outstandingPrincipal)
      ..writeByte(24)
      ..write(obj.outstandingAmount)
      ..writeByte(25)
      ..write(obj.remainingMonths)
      ..writeByte(26)
      ..write(obj.description)
      ..writeByte(27)
      ..write(obj.paymentHistory);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
