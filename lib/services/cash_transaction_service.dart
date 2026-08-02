import '../database/models/cash_transaction_model.dart';
import '../repositories/cash_transaction_repository.dart';

class CashTransactionService {
  final CashTransactionRepository _repository =
      CashTransactionRepository();

  List<CashTransactionModel> getTransactions() {
    return _repository.getTransactions();
  }

  Future<void> addTransaction({
    required String type,
    required double amount,
    String note = '',
  }) async {
    await _repository.addTransaction(
      CashTransactionModel(
        type: type,
        amount: amount,
        date: DateTime.now(),
        note: note,
      ),
    );
  }

  Future<void> deleteTransaction(
    int index,
  ) async {
    await _repository.deleteTransaction(index);
  }

  Future<void> clearAll() async {
    await _repository.clearAll();
  }
}