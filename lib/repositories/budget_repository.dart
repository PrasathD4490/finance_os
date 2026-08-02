import '../database/boxes/budget_box.dart';
import '../database/models/budget_model.dart';

class BudgetRepository {
  List<BudgetModel> getBudgets() {
    return BudgetBox.box.values.toList();
  }

  Future<void> addBudget(BudgetModel budget) async {
    await BudgetBox.box.add(budget);
  }

  Future<void> updateBudget(
    int index,
    BudgetModel budget,
  ) async {
    await BudgetBox.box.putAt(index, budget);
  }

  Future<void> deleteBudget(int index) async {
    await BudgetBox.box.deleteAt(index);
  }
}