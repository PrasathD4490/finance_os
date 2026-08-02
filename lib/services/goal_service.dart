import '../database/models/goal_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/cloud/goal_cloud_repository.dart';

class GoalService {
  final GoalRepository _local = GoalRepository();
  final GoalCloudRepository _cloud = GoalCloudRepository();

  List<GoalModel> getGoals() {
    return _local.getGoals();
  }

  Future<void> addGoal(GoalModel goal) async {
    await _local.addGoal(goal);

    try {
      await _cloud.addGoal(goal);
    } catch (_) {}
  }

  Future<void> updateGoal(
    int index,
    GoalModel goal,
  ) async {
    await _local.updateGoal(index, goal);
  }

  Future<void> deleteGoal(int index) async {
    await _local.deleteGoal(index);
  }
}