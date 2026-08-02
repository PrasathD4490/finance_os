import 'package:hive/hive.dart';

import '../../core/constants/hive_boxes.dart';
import '../models/transaction_model.dart';

class TransactionBox {
  static Box<TransactionModel> get box =>
      Hive.box<TransactionModel>(
        HiveBoxes.transactions,
      );
}