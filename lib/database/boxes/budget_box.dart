import 'package:hive_flutter/hive_flutter.dart';

import '../models/budget_model.dart';

class BudgetBox {
  static Box<BudgetModel> get box =>
      Hive.box<BudgetModel>('budgets');
}