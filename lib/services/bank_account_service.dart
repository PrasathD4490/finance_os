import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../database/boxes/bank_account_box.dart';
import '../database/models/bank_account_model.dart';
import '../repositories/bank_account_repository.dart';

class BankAccountService {
  final BankAccountRepository _repository = BankAccountRepository();

  List<BankAccountModel> getAccounts() => _repository.getAccounts();

  int? get primaryIndex {
    final accounts = getAccounts();
    for (var i = 0; i < accounts.length; i++) {
      if (accounts[i].isPrimary) return i;
    }
    return accounts.isEmpty ? null : 0;
  }

  BankAccountModel? get primaryAccount {
    final i = primaryIndex;
    if (i == null) return null;
    return getAccounts()[i];
  }

  Future<void> addAccount(BankAccountModel account) async {
    if (account.isPrimary) {
      await _clearPrimaryFlags();
    } else if (getAccounts().isEmpty) {
      account.isPrimary = true;
    }
    await _repository.addAccount(account);
  }

  Future<void> updateAccount(int index, BankAccountModel account) async {
    if (account.isPrimary) {
      await _clearPrimaryFlags(exceptIndex: index);
    }
    await _repository.updateAccount(index, account);
  }

  Future<void> deleteAccount(int index) async {
    final wasPrimary = getAccounts()[index].isPrimary;
    await _repository.deleteAccount(index);
    if (wasPrimary) {
      final accounts = getAccounts();
      if (accounts.isNotEmpty) {
        accounts[0].isPrimary = true;
        await _repository.updateAccount(0, accounts[0]);
      }
    }
  }

  Future<void> setPrimary(int index) async {
    await _clearPrimaryFlags();
    final account = getAccounts()[index];
    account.isPrimary = true;
    await _repository.updateAccount(index, account);
  }

  Future<void> _clearPrimaryFlags({int? exceptIndex}) async {
    final accounts = getAccounts();
    for (var i = 0; i < accounts.length; i++) {
      if (exceptIndex != null && i == exceptIndex) continue;
      if (!accounts[i].isPrimary) continue;
      accounts[i].isPrimary = false;
      await _repository.updateAccount(i, accounts[i]);
    }
  }

  Future<void> deposit(int index, double amount) async {
    if (amount <= 0) throw Exception('Amount must be greater than zero.');
    final account = getAccounts()[index];
    account.balance += amount;
    await updateAccount(index, account);
  }

  Future<void> withdraw(int index, double amount) async {
    if (amount <= 0) throw Exception('Amount must be greater than zero.');
    final account = getAccounts()[index];
    if (amount > account.balance) {
      throw Exception('Insufficient bank balance.');
    }
    account.balance -= amount;
    await updateAccount(index, account);
  }

  /// Credit salary (or any income) to an account — defaults to primary.
  Future<void> creditSalary({
    int? bankIndex,
    required double amount,
    String note = 'Salary credit',
  }) async {
    final index = bankIndex ?? primaryIndex;
    if (index == null) {
      throw Exception('Add a bank account first.');
    }
    await deposit(index, amount);
  }

  double getTotalBalance() {
    var total = 0.0;
    for (final account in getAccounts()) {
      total += account.balance;
    }
    return total;
  }

  /// True when primary (or total) bank funds can't cover next month EMI burden.
  bool isLowForEmi(double monthlyEmi) {
    if (monthlyEmi <= 0) return false;
    final primary = primaryAccount;
    final balance = primary?.balance ?? getTotalBalance();
    return balance < monthlyEmi;
  }

  Listenable listenable() => BankAccountBox.box.listenable();
}
