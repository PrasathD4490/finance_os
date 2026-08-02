import 'account_transaction.dart';

class AccountService {
  final List<AccountTransaction> _transactions = [];

  List<AccountTransaction> get allTransactions =>
      List.unmodifiable(_transactions);

  void post(
    AccountTransaction transaction,
  ) {
    _transactions.add(transaction);
  }
}