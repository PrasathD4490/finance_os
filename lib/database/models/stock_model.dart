import 'package:hive/hive.dart';

part 'stock_model.g.dart';

@HiveType(typeId: 5)
class StockModel extends HiveObject {
  @HiveField(0)
  String company;

  @HiveField(1)
  String symbol;

  @HiveField(2)
  int quantity;

  @HiveField(3)
  double buyPrice;

  @HiveField(4)
  double currentPrice;

  StockModel({
    required this.company,
    required this.symbol,
    required this.quantity,
    required this.buyPrice,
    required this.currentPrice,
  });

  double get investment => quantity * buyPrice;

  double get currentValue => quantity * currentPrice;

  double get profitLoss => currentValue - investment;
}