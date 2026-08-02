import 'finance_service.dart';

class ReportService {
  final FinanceService finance =
      FinanceService();

  Map<String, double> summary() {
    return {
      "income": finance.getTotalIncome(),
      "expense": finance.getTotalExpense(),
      "loan": finance.getLoanAmount(),
      "investment": finance.getStockInvestment(),
      "portfolio": finance.getCurrentPortfolio(),
      "netWorth": finance.getNetWorth(),
    };
  }
}