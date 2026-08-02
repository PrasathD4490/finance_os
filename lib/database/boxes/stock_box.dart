import 'package:hive/hive.dart';

import '../../core/constants/hive_boxes.dart';
import '../models/stock_model.dart';

class StockBox {
  static Box<StockModel> get box =>
      Hive.box<StockModel>(HiveBoxes.stocks);
}