import 'account_type.dart';

enum EntryType {
  debit,
  credit,
}

class AccountEntry {
  final AccountType accountType;
  final EntryType entryType;
  final double amount;

  const AccountEntry({
    required this.accountType,
    required this.entryType,
    required this.amount,
  });
}