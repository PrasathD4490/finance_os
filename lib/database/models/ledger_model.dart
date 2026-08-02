import 'package:hive/hive.dart';

part 'ledger_model.g.dart';

@HiveType(typeId: 12)
class LedgerModel extends HiveObject {
  @HiveField(0)
  String personName;

  @HiveField(1)
  bool moneyGiven;

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  DateTime? dueDate;

  @HiveField(5)
  bool settled;

  LedgerModel({
    required this.personName,
    required this.moneyGiven,
    required this.amount,
    required this.date,
    this.dueDate,
    this.settled = false,
  });
}