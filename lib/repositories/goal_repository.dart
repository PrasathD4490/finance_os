import '../database/boxes/goal_box.dart';
import '../database/models/goal_model.dart';

class GoalRepository {
  List<GoalModel> getGoals() {
    return GoalBox.box.values.toList();
  }

  Future<void> addGoal(GoalModel goal) async {
    await GoalBox.box.add(goal);
  }

  Future<void> updateGoal(
    int index,
    GoalModel goal,
  ) async {
    await GoalBox.box.putAt(index, goal);
  }

  Future<void> deleteGoal(int index) async {
    await GoalBox.box.deleteAt(index);
  }
}