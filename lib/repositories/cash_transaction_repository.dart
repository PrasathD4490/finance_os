import '../database/boxes/cash_transaction_box.dart';
import '../database/models/cash_transaction_model.dart';

class CashTransactionRepository {
  List<CashTransactionModel> getTransactions() {
    return CashTransactionBox.box.values.toList();
  }

  Future<void> addTransaction(
    CashTransactionModel transaction,
  ) async {
    await CashTransactionBox.box.add(transaction);
  }

  Future<void> deleteTransaction(
    int index,
  ) async {
    await CashTransactionBox.box.deleteAt(index);
  }

  Future<void> clearAll() async {
    await CashTransactionBox.box.clear();
  }
}