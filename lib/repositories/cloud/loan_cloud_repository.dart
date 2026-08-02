import 'package:cloud_firestore/cloud_firestore.dart';

import '../../database/models/loan_model.dart';
import '../../services/firestore_service.dart';

class LoanCloudRepository {
  final FirestoreService firestore =
      FirestoreService();

  Future<void> addLoan(
    LoanModel loan,
  ) async {
    await firestore
        .collection("loans")
        .add({
      "name": loan.loanName,
      "amount": loan.principalAmount,
      "interest": loan.interestRate,
      "tenure": loan.tenureMonths,
      "emi": loan.emi,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>
      streamLoans() {
    return firestore
        .collection("loans")
        .snapshots();
  }
}