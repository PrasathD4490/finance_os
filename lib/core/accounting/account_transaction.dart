import 'account_entry.dart';

class AccountTransaction {
  final String id;
  final String source;
  final String title;
  final DateTime date;
  final List<AccountEntry> entries;

  const AccountTransaction({
    required this.id,
    required this.source,
    required this.title,
    required this.date,
    required this.entries,
  });
}