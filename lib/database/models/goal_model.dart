import 'package:hive/hive.dart';

part 'goal_model.g.dart';

@HiveType(typeId: 4)
class GoalModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  double targetAmount;

  @HiveField(2)
  double savedAmount;

  @HiveField(3)
  DateTime targetDate;

  GoalModel({
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.targetDate,
  });

  double get progress =>
      targetAmount == 0 ? 0 : savedAmount / targetAmount;
}