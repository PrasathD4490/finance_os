import '../database/boxes/transaction_box.dart';
import '../database/models/transaction_model.dart';

class AnalyticsService {
  List<TransactionModel> getTransactions() {
    return TransactionBox.box.values.toList();
  }

  List<TransactionModel> getRecentTransactions() {
    final list = getTransactions();

    list.sort((a, b) => b.date.compareTo(a.date));

    return list.take(5).toList();
  }

  double incomeThisMonth() {
    final now = DateTime.now();

    double total = 0;

    for (final t in getTransactions()) {
      if (t.isIncome &&
          t.date.month == now.month &&
          t.date.year == now.year) {
        total += t.amount;
      }
    }

    return total;
  }

  double expenseThisMonth() {
    final now = DateTime.now();

    double total = 0;

    for (final t in getTransactions()) {
      if (!t.isIncome &&
          t.date.month == now.month &&
          t.date.year == now.year) {
        total += t.amount;
      }
    }

    return total;
  }
}