import '../database/boxes/transaction_box.dart';

class StatisticsService {
  double highestIncome() {
    double max = 0;

    for (final t in TransactionBox.box.values) {
      if (t.isIncome && t.amount > max) {
        max = t.amount;
      }
    }

    return max;
  }

  double highestExpense() {
    double max = 0;

    for (final t in TransactionBox.box.values) {
      if (!t.isIncome && t.amount > max) {
        max = t.amount;
      }
    }

    return max;
  }
}
