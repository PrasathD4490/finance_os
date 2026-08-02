import 'package:hive/hive.dart';

part 'cash_transaction_model.g.dart';

@HiveType(typeId: 7)
class CashTransactionModel extends HiveObject {
  @HiveField(0)
  String type; // Deposit / Withdrawal

  @HiveField(1)
  double amount;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String note;

  CashTransactionModel({
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
  });
}