import '../database/models/monthly_report_model.dart';
import '../repositories/monthly_report_repository.dart';
import 'finance_service.dart';

class MonthlyReportService {
  final MonthlyReportRepository _repository =
      MonthlyReportRepository();

  final FinanceService _finance =
      FinanceService();

  Future<void> generateCurrentMonth(
    String month,
  ) async {
    final report = MonthlyReportModel(
      month: month,
      income: _finance.getTotalIncome(),
      expense: _finance.getTotalExpense(),
      investment:
          _finance.getStockInvestment(),
      loan: _finance.getLoanAmount(),
    );

    await _repository.addReport(report);
  }

  List<MonthlyReportModel> getReports() {
    return _repository.getReports();
  }

  Future<void> clearReports() async {
    await _repository.clearReports();
  }
}