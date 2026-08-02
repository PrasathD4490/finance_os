import 'package:hive/hive.dart';

import '../../core/constants/hive_boxes.dart';
import '../models/loan_model.dart';

class LoanBox {
  static Box<LoanModel> get box =>
      Hive.box<LoanModel>(HiveBoxes.loans);
}