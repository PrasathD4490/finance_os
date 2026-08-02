import '../database/boxes/bank_account_box.dart';
import '../database/models/bank_account_model.dart';

class BankAccountRepository {
  List<BankAccountModel> getAccounts() {
    return BankAccountBox.box.values.toList();
  }

  Future<void> addAccount(BankAccountModel account) async {
    await BankAccountBox.box.add(account);
  }

  Future<void> updateAccount(
    int index,
    BankAccountModel account,
  ) async {
    await BankAccountBox.box.putAt(index, account);
  }

  Future<void> deleteAccount(int index) async {
    await BankAccountBox.box.deleteAt(index);
  }

  int findAccountIndex(String bankName) {
    final accounts = BankAccountBox.box.values.toList();

    for (int i = 0; i < accounts.length; i++) {
      if (accounts[i].bankName == bankName) {
        return i;
      }
    }

    return -1;
  }
}