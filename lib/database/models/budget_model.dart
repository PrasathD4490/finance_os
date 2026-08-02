import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 3)
class BudgetModel extends HiveObject {
  @HiveField(0)
  String category;

  @HiveField(1)
  double limit;

  @HiveField(2)
  double spent;

  BudgetModel({
    required this.category,
    required this.limit,
    required this.spent,
  });

  double get remaining => limit - spent;
}