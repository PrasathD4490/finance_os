import '../database/boxes/monthly_report_box.dart';
import '../database/models/monthly_report_model.dart';

class MonthlyReportRepository {
  List<MonthlyReportModel> getReports() {
    return MonthlyReportBox.box.values.toList();
  }

  Future<void> addReport(
    MonthlyReportModel report,
  ) async {
    await MonthlyReportBox.box.add(report);
  }

  Future<void> clearReports() async {
    await MonthlyReportBox.box.clear();
  }
}