import '../database/boxes/bank_transfer_box.dart';
import '../database/models/bank_transfer_model.dart';

class BankTransferRepository {
  List<BankTransferModel> getTransfers() {
    return BankTransferBox.box.values.toList();
  }

  Future<void> addTransfer(
    BankTransferModel transfer,
  ) async {
    await BankTransferBox.box.add(transfer);
  }

  Future<void> deleteTransfer(
    int index,
  ) async {
    await BankTransferBox.box.deleteAt(index);
  }

  Future<void> clearTransfers() async {
    await BankTransferBox.box.clear();
  }
}