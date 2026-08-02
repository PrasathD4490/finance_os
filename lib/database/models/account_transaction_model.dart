import 'package:hive/hive.dart';

part 'account_transaction_model.g.dart';

@HiveType(typeId: 11)
class AccountTransactionModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String fromAccount;

  @HiveField(4)
  String toAccount;

  AccountTransactionModel({
    required this.title,
    required this.date,
    required this.amount,
    required this.fromAccount,
    required this.toAccount,
  });
}