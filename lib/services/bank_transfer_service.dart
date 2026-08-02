import '../database/models/bank_transfer_model.dart';
import '../repositories/bank_transfer_repository.dart';

class BankTransferService {
  final BankTransferRepository _repository =
      BankTransferRepository();

  List<BankTransferModel> getTransfers() {
    return _repository.getTransfers();
  }

  Future<void> addTransfer({
    required String from,
    required String to,
    required double amount,
    String note = '',
  }) async {
    await _repository.addTransfer(
      BankTransferModel(
        from: from,
        to: to,
        amount: amount,
        date: DateTime.now(),
        note: note,
      ),
    );
  }

  Future<void> clearTransfers() async {
    await _repository.clearTransfers();
  }
}