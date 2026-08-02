import 'package:hive/hive.dart';

part 'cash_wallet_model.g.dart';

@HiveType(typeId: 6)
class CashWalletModel extends HiveObject {
  @HiveField(0)
  double balance;

  @HiveField(1)
  DateTime lastUpdated;

  CashWalletModel({
    required this.balance,
    required this.lastUpdated,
  });
}