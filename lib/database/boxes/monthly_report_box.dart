import 'package:hive_flutter/hive_flutter.dart';

import '../models/monthly_report_model.dart';

class MonthlyReportBox {
  static Box<MonthlyReportModel> get box =>
      Hive.box<MonthlyReportModel>(
        'monthly_reports',
      );
}