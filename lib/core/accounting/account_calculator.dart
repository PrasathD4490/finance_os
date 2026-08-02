import 'account_entry.dart';

class AccountCalculator {
  static double balance(
    List<AccountEntry> entries,
  ) {
    double total = 0;

    for (final entry in entries) {
      if (entry.entryType == EntryType.debit) {
        total += entry.amount;
      } else {
        total -= entry.amount;
      }
    }

    return total;
  }
}