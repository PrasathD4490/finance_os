import '../database/boxes/loan_box.dart';
import '../database/models/loan_model.dart';

class DashboardService {
  List<LoanModel> getLoans() {
    return LoanBox.box.values.toList();
  }

  double getTotalLoanAmount() {
    double total = 0;

    for (final loan in getLoans()) {
      total += loan.principalAmount;
    }

    return total;
  }

  double getTotalMonthlyEMI() {
    double total = 0;

    for (final loan in getLoans()) {
      total += loan.emi;
    }

    return total;
  }

  double getTotalInterest() {
    double total = 0;

    for (final loan in getLoans()) {
      total += loan.totalInterest;
    }

    return total;
  }

  double getTotalPayable() {
    double total = 0;

    for (final loan in getLoans()) {
      total += loan.totalRepayment;
    }

    return total;
  }

  int getLoanCount() {
    return getLoans().length;
  }
}