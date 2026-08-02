import 'package:flutter/foundation.dart';

import 'bank_account_service.dart';
import 'cash_wallet_service.dart';
import 'bank_transfer_service.dart';

class MoneyTransferService {
  final BankAccountService bankService =
      BankAccountService();

  final CashWalletService cashService =
      CashWalletService();

  final BankTransferService transferService =
      BankTransferService();

  Future<bool> bankToCash({
    required int bankIndex,
    required double amount,
  }) async {
    final accounts = bankService.getAccounts();

    if (bankIndex >= accounts.length) {
      return false;
    }

    if (amount <= 0) {
      return false;
    }

    if (accounts[bankIndex].balance < amount) {
      return false;
    }

    await bankService.withdraw(
      bankIndex,
      amount,
    );

    final cash =
        cashService.getBalance() + amount;

    await cashService.updateBalance(cash);

    await transferService.addTransfer(
      from: accounts[bankIndex].bankName,
      to: "Cash Wallet",
      amount: amount,
    );

    debugPrint("Bank → Cash completed");

    return true;
  }

  Future<bool> cashToBank({
    required int bankIndex,
    required double amount,
  }) async {
    final accounts = bankService.getAccounts();

    if (bankIndex >= accounts.length) {
      return false;
    }

    if (amount <= 0) {
      return false;
    }

    final cash = cashService.getBalance();

    if (cash < amount) {
      return false;
    }

    await cashService.updateBalance(
      cash - amount,
    );

    await bankService.deposit(
      bankIndex,
      amount,
    );

    await transferService.addTransfer(
      from: "Cash Wallet",
      to: accounts[bankIndex].bankName,
      amount: amount,
    );

    debugPrint("Cash → Bank completed");

    return true;
  }
}