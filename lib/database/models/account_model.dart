import 'package:hive/hive.dart';

part 'account_model.g.dart';

@HiveType(typeId: 10)
class AccountModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String type;

  @HiveField(2)
  double balance;

  AccountModel({
    required this.name,
    required this.type,
    required this.balance,
  });
}