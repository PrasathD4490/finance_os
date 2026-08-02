import 'package:cloud_firestore/cloud_firestore.dart';

import '../../database/models/transaction_model.dart';
import '../../services/firestore_service.dart';

class TransactionCloudRepository {
  final FirestoreService firestore =
      FirestoreService();

  Future<void> addTransaction(
    TransactionModel transaction,
  ) async {
    await firestore
        .collection("transactions")
        .add({
      "title": transaction.title,
      "amount": transaction.amount,
      "category": transaction.category,
      "isIncome": transaction.isIncome,
      "date":
          transaction.date.toIso8601String(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>
      streamTransactions() {
    return firestore
        .collection("transactions")
        .snapshots();
  }
}