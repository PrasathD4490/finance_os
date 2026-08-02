import '../database/models/budget_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/cloud/budget_cloud_repository.dart';

class BudgetService {
  final BudgetRepository _local = BudgetRepository();
  final BudgetCloudRepository _cloud = BudgetCloudRepository();

  List<BudgetModel> getBudgets() {
    return _local.getBudgets();
  }

  Future<void> addBudget(BudgetModel budget) async {
    await _local.addBudget(budget);

    try {
      await _cloud.addBudget(budget);
    } catch (_) {}
  }

  Future<void> updateBudget(
    int index,
    BudgetModel budget,
  ) async {
    await _local.updateBudget(index, budget);
  }

  Future<void> deleteBudget(int index) async {
    await _local.deleteBudget(index);
  }
}