import '../database/models/loan_model.dart';
import '../repositories/loan_repository.dart';
import '../repositories/cloud/loan_cloud_repository.dart';

class LoanService {
  final LoanRepository _local = LoanRepository();
  final LoanCloudRepository _cloud = LoanCloudRepository();

  List<LoanModel> getLoans() {
    return _local.getLoans();
  }

  Future<void> addLoan(LoanModel loan) async {
    await _local.addLoan(loan);

    try {
      await _cloud.addLoan(loan);
    } catch (_) {}
  }

  Future<void> updateLoan(
    int index,
    LoanModel loan,
  ) async {
    await _local.updateLoan(index, loan);
  }

  Future<void> deleteLoan(int index) async {
    await _local.deleteLoan(index);
  }
}