import 'package:hive/hive.dart';

part 'bank_account_model.g.dart';

@HiveType(typeId: 1)
class BankAccountModel extends HiveObject {
  @HiveField(0)
  String bankName;

  @HiveField(1)
  String accountNumber;

  @HiveField(2)
  String accountType;

  @HiveField(3)
  double balance;

  @HiveField(4)
  String ifsc;

  @HiveField(5)
  String branch;

  @HiveField(6)
  bool isPrimary;

  BankAccountModel({
    required this.bankName,
    required this.accountNumber,
    required this.accountType,
    required this.balance,
    required this.ifsc,
    required this.branch,
    this.isPrimary = false,
  });
}