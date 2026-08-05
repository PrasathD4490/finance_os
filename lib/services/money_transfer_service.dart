import 'package:flutter/foundation.dart';

import '../database/boxes/loan_box.dart';
import '../database/models/loan_model.dart';
import 'bank_account_service.dart';
import 'bank_transfer_service.dart';
import 'cash_wallet_service.dart';
import 'loan_service.dart';
import 'notification/notification_service.dart';

class MoneyTransferService {
  final BankAccountService bankService = BankAccountService();
  final CashWalletService cashService = CashWalletService();
  final BankTransferService transferService = BankTransferService();
  final LoanService loanService = LoanService();

  Future<bool> bankToCash({
    required int bankIndex,
    required double amount,
  }) async {
    try {
      final accounts = bankService.getAccounts();
      if (bankIndex >= accounts.length) return false;

      await bankService.withdraw(bankIndex, amount);
      final cash = cashService.getBalance() + amount;
      await cashService.updateBalance(cash);
      await transferService.addTransfer(
        from: accounts[bankIndex].bankName,
        to: 'Cash Wallet',
        amount: amount,
        note: 'Bank → Cash',
      );
      return true;
    } catch (e) {
      debugPrint('bankToCash failed: $e');
      return false;
    }
  }

  Future<bool> cashToBank({
    required int bankIndex,
    required double amount,
  }) async {
    try {
      final accounts = bankService.getAccounts();
      if (bankIndex >= accounts.length) return false;
      if (amount <= 0) return false;

      final cash = cashService.getBalance();
      if (cash < amount) return false;

      await cashService.updateBalance(cash - amount);
      await bankService.deposit(bankIndex, amount);
      await transferService.addTransfer(
        from: 'Cash Wallet',
        to: accounts[bankIndex].bankName,
        amount: amount,
        note: 'Cash → Bank',
      );
      return true;
    } catch (e) {
      debugPrint('cashToBank failed: $e');
      return false;
    }
  }

  /// Credit salary (or any income) to an account — defaults to primary.
  /// Also logs transfer history.
  Future<void> creditSalary({
    int? bankIndex,
    required double amount,
    String note = 'Salary credit',
  }) async {
    final index = bankIndex ?? bankService.primaryIndex;
    if (index == null) {
      throw Exception('Add a bank account first.');
    }
    final accounts = bankService.getAccounts();
    await bankService.creditSalary(
      bankIndex: index,
      amount: amount,
      note: note,
    );
    await transferService.addTransfer(
      from: 'Salary / Income',
      to: accounts[index].bankName,
      amount: amount,
      note: note,
    );
  }

  /// Debit bank and apply loan payment in one step.
  Future<LoanModel> payEmiFromBank({
    required int bankIndex,
    required int loanIndex,
    required LoanModel loan,
    required double amount,
  }) async {
    final accounts = bankService.getAccounts();
    if (bankIndex < 0 || bankIndex >= accounts.length) {
      throw Exception('Select a bank account.');
    }
    if (amount <= 0) throw Exception('Enter a valid amount.');
    if (accounts[bankIndex].balance < amount) {
      throw Exception('Insufficient bank balance.');
    }

    await bankService.withdraw(bankIndex, amount);
    final updated = await loanService.applyPayment(
      index: loanIndex,
      loan: loan,
      amount: amount,
    );

    await transferService.addTransfer(
      from: accounts[bankIndex].bankName,
      to: 'EMI · ${loan.loanName}',
      amount: amount,
      note: 'Loan EMI payment',
    );

    return updated;
  }

  /// Notify if primary/total bank can't cover monthly EMI.
  Future<void> checkLowBalanceAlert(double monthlyEmi) async {
    if (!bankService.isLowForEmi(monthlyEmi)) return;

    final primary = bankService.primaryAccount;
    final bal = primary?.balance ?? bankService.getTotalBalance();
    final name = primary?.bankName ?? 'Banks';

    await NotificationService.instance.showNotification(
      title: 'Low bank balance for EMI',
      body:
          '$name has ₹${bal.toStringAsFixed(0)} but monthly EMI is '
          '₹${monthlyEmi.toStringAsFixed(0)}. Add funds before due dates.',
    );
  }

  double get monthlyEmiBurden {
    var total = 0.0;
    for (final loan in LoanBox.box.values) {
      if (loan.status == 'Active' && loan.remainingMonths > 0) {
        total += loan.emi;
      }
    }
    return total;
  }
}
