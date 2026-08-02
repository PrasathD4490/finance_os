import '../database/models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/cloud/transaction_cloud_repository.dart';

class TransactionService {
  final TransactionRepository _local =
      TransactionRepository();

  final TransactionCloudRepository _cloud =
      TransactionCloudRepository();

  List<TransactionModel> getTransactions() {
    return _local.getTransactions();
  }

  Future<void> addTransaction(
    TransactionModel transaction,
  ) async {
    await _local.addTransaction(transaction);

    try {
      await _cloud.addTransaction(transaction);
    } catch (_) {}
  }

  Future<void> updateTransaction(
    int index,
    TransactionModel transaction,
  ) async {
    await _local.updateTransaction(
      index,
      transaction,
    );
  }

  Future<void> deleteTransaction(
    int index,
  ) async {
    await _local.deleteTransaction(index);
  }
}