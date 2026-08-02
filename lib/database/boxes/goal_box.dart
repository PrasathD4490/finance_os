import 'package:hive/hive.dart';

import '../../core/constants/hive_boxes.dart';
import '../models/goal_model.dart';

class GoalBox {
  static Box<GoalModel> get box =>
      Hive.box<GoalModel>(HiveBoxes.goals);
}