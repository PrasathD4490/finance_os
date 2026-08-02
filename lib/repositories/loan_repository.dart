import '../database/boxes/loan_box.dart';
import '../database/models/loan_model.dart';

class LoanRepository {
  List<LoanModel> getLoans() {
    return LoanBox.box.values.toList();
  }

  Future<void> addLoan(LoanModel loan) async {
    await LoanBox.box.add(loan);
  }

  Future<void> deleteLoan(int index) async {
    await LoanBox.box.deleteAt(index);
  }

  Future<void> updateLoan(
    int index,
    LoanModel loan,
  ) async {
    await LoanBox.box.putAt(index, loan);
  }
}