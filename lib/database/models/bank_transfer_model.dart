import 'package:hive/hive.dart';

part 'bank_transfer_model.g.dart';

@HiveType(typeId: 8)
class BankTransferModel extends HiveObject {
  @HiveField(0)
  String from;

  @HiveField(1)
  String to;

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String note;

  BankTransferModel({
    required this.from,
    required this.to,
    required this.amount,
    required this.date,
    this.note = '',
  });
}
