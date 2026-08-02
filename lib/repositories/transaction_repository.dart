import '../database/boxes/transaction_box.dart';
import '../database/models/transaction_model.dart';

class TransactionRepository {
  List<TransactionModel> getTransactions() {
    return TransactionBox.box.values.toList();
  }

  Future<void> addTransaction(
    TransactionModel transaction,
  ) async {
    await TransactionBox.box.add(transaction);
  }

  Future<void> updateTransaction(
    int index,
    TransactionModel transaction,
  ) async {
    await TransactionBox.box.putAt(
      index,
      transaction,
    );
  }

  Future<void> deleteTransaction(
    int index,
  ) async {
    await TransactionBox.box.deleteAt(index);
  }
}