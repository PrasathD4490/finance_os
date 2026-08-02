import '../database/models/transaction_model.dart';

class SearchService {
  List<TransactionModel> searchTransactions(
    List<TransactionModel> list,
    String keyword,
  ) {
    return list
        .where(
          (t) => t.title
              .toLowerCase()
              .contains(
                keyword.toLowerCase(),
              ),
        )
        .toList();
  }
}