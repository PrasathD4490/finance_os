import 'package:cloud_firestore/cloud_firestore.dart';

import '../../database/models/budget_model.dart';
import '../../services/firestore_service.dart';

class BudgetCloudRepository {
  final FirestoreService firestore =
      FirestoreService();

  Future<void> addBudget(
    BudgetModel budget,
  ) async {
    await firestore
        .collection("budgets")
        .add({
      "category": budget.category,
      "limit": budget.limit,
      "spent": budget.spent,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>
      streamBudgets() {
    return firestore
        .collection("budgets")
        .snapshots();
  }
}