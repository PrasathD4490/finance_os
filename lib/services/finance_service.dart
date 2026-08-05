import '../database/boxes/bank_account_box.dart';
import '../database/boxes/cash_wallet_box.dart';
import '../database/boxes/loan_box.dart';
import '../database/boxes/stock_box.dart';
import '../database/boxes/transaction_box.dart';
import '../database/models/loan_model.dart';
import '../database/models/transaction_model.dart';

class FinanceService {
  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Calendar days until next EMI (negative = overdue).
  int daysUntilEmi(LoanModel loan) {
    final today = _dateOnly(DateTime.now());
    final due = _dateOnly(loan.nextEmiDate);
    return due.difference(today).inDays;
  }

  String emiDueLabel(LoanModel loan) {
    final days = daysUntilEmi(loan);
    if (days < 0) return 'Overdue by ${-days} days';
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due in 1 day';
    return 'Due in $days days';
  }

  /// Active loans soonest-due first.
  List<LoanModel> getUpcomingEmis() {
    final loans = LoanBox.box.values
        .where((l) => l.status == 'Active' && l.remainingMonths > 0)
        .toList();
    loans.sort((a, b) => a.nextEmiDate.compareTo(b.nextEmiDate));
    return loans;
  }

  /// EMIs whose next due falls in [year]/[month] (1–12).
  List<LoanModel> getEmisForMonth(int year, int month) {
    return getUpcomingEmis()
        .where(
          (l) => l.nextEmiDate.year == year && l.nextEmiDate.month == month,
        )
        .toList();
  }

  /// Map day-of-month → loans due that day in the month.
  Map<int, List<LoanModel>> getEmiCalendarDays(int year, int month) {
    final map = <int, List<LoanModel>>{};
    for (final loan in getEmisForMonth(year, month)) {
      final day = loan.nextEmiDate.day;
      map.putIfAbsent(day, () => []).add(loan);
    }
    return map;
  }

  double monthIncome(int year, int month) {
    var total = 0.0;
    for (final t in TransactionBox.box.values) {
      if (t.isIncome && t.date.year == year && t.date.month == month) {
        total += t.amount;
      }
    }
    return total;
  }

  double monthExpense(int year, int month) {
    var total = 0.0;
    for (final t in TransactionBox.box.values) {
      if (!t.isIncome && t.date.year == year && t.date.month == month) {
        total += t.amount;
      }
    }
    return total;
  }

  List<TransactionModel> getMonthTransactions(int year, int month) {
    return TransactionBox.box.values
        .where((t) => t.date.year == year && t.date.month == month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  LoanModel? get nextEmi {
    final list = getUpcomingEmis();
    return list.isEmpty ? null : list.first;
  }

  String emiTickerLine(LoanModel loan) {
    return 'Your EMI for ${loan.loanName} (${loan.lenderName}) is ${emiDueLabel(loan).toLowerCase()}';
  }

  double getTotalIncome() {
    double total = 0;

    for (final transaction in TransactionBox.box.values) {
      if (transaction.isIncome) {
        total += transaction.amount;
      }
    }

    return total;
  }

  double getTotalExpense() {
    double total = 0;

    for (final transaction in TransactionBox.box.values) {
      if (!transaction.isIncome) {
        total += transaction.amount;
      }
    }

    return total;
  }
int getFinancialHealthScore() {
  final income = getTotalIncome();
  final expense = getTotalExpense();
  final loan = getLoanAmount();
  final investment = getStockInvestment();

  int score = 100;

  if (income > 0) {
    final expenseRatio = expense / income;

    if (expenseRatio > 0.9) {
      score -= 30;
    } else if (expenseRatio > 0.7) {
      score -= 15;
    }
  }

  if (loan > income * 5 && income > 0) {
    score -= 20;
  }

  if (investment > 0) {
    score += 10;
  }

  if (getBalance() < 0) {
    score -= 20;
  }

  if (score > 100) score = 100;
  if (score < 0) score = 0;

  return score;
}
  double getBalance() {
    return getTotalIncome() - getTotalExpense();
  }

double getLoanAmount() {
  double total = 0;

  for (final loan in LoanBox.box.values) {
    if (loan.status == "Active") {
      total += loan.outstandingAmount;
    }
  }

  return total;
}

  double getMonthlyEMI() {
    double total = 0;

    for (final loan in LoanBox.box.values) {
      if (loan.status == "Active") {
        total += loan.emi;
      }
    }

    return total;
  }

  double getStockInvestment() {
    double total = 0;

    for (final stock in StockBox.box.values) {
      total += stock.investment;
    }

    return total;
  }

  double getCurrentPortfolio() {
    double total = 0;

    for (final stock in StockBox.box.values) {
      total += stock.currentValue;
    }

    return total;
  }

  double getProfitLoss() {
    return getCurrentPortfolio() - getStockInvestment();
  }

  // NEW
  double getCashBalance() {
    if (CashWalletBox.box.isEmpty) {
      return 0;
    }

    return CashWalletBox.box.getAt(0)?.balance ?? 0;
  }

  // NEW
  double getBankBalance() {
    double total = 0;

    for (final account in BankAccountBox.box.values) {
      total += account.balance;
    }

    return total;
  }

  // NEW
  double getTotalAssets() {
    return getCashBalance() +
        getBankBalance() +
        getCurrentPortfolio();
  }

  // NEW
  double getNetWorth() {
    return getTotalAssets() - getLoanAmount();
  }
}