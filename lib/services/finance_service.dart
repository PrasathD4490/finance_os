import '../database/boxes/bank_account_box.dart';
import '../database/boxes/cash_wallet_box.dart';
import '../database/boxes/loan_box.dart';
import '../database/boxes/stock_box.dart';
import '../database/boxes/transaction_box.dart';

class FinanceService {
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