import '../database/models/bank_account_model.dart';
import '../repositories/bank_account_repository.dart';

class BankAccountService {
  final BankAccountRepository _repository =
      BankAccountRepository();

  List<BankAccountModel> getAccounts() {
    return _repository.getAccounts();
  }

  Future<void> addAccount(
    BankAccountModel account,
  ) async {
    await _repository.addAccount(account);
  }

  Future<void> updateAccount(
    int index,
    BankAccountModel account,
  ) async {
    await _repository.updateAccount(
      index,
      account,
    );
  }

  Future<void> deleteAccount(
    int index,
  ) async {
    await _repository.deleteAccount(index);
  }

  Future<void> deposit(
    int index,
    double amount,
  ) async {
    final account = getAccounts()[index];

    account.balance += amount;

    await updateAccount(index, account);
  }

  Future<void> withdraw(
    int index,
    double amount,
  ) async {
    final account = getAccounts()[index];

    if (amount > account.balance) {
      return;
    }

    account.balance -= amount;

    await updateAccount(index, account);
  }

  double getTotalBalance() {
    double total = 0;

    for (final account in getAccounts()) {
      total += account.balance;
    }

    return total;
  }
}