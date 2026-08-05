import '../database/boxes/loan_box.dart';
import '../database/models/loan_model.dart';
import '../repositories/cloud/loan_cloud_repository.dart';
import '../repositories/loan_repository.dart';

class LoanService {
  final LoanRepository _local = LoanRepository();
  final LoanCloudRepository _cloud = LoanCloudRepository();

  List<LoanModel> getLoans() => _local.getLoans();

  Future<void> addLoan(LoanModel loan) async {
    await _local.addLoan(loan);
    try {
      await _cloud.addLoan(loan);
    } catch (_) {}
  }

  Future<void> updateLoan(int index, LoanModel loan) async {
    await _local.updateLoan(index, loan);
  }

  Future<void> deleteLoan(int index) async {
    await _local.deleteLoan(index);
  }

  /// Preview how a payment changes outstanding / remaining months (EMI fixed).
  Map<String, double> previewPayment({
    required LoanModel loan,
    required double amount,
  }) {
    final applied =
        amount > loan.outstandingAmount ? loan.outstandingAmount : amount;
    var outstanding = loan.outstandingAmount - applied;
    if (outstanding < 0.01) outstanding = 0;

    var remainingMonths = 0;
    if (outstanding > 0 && loan.emi > 0) {
      remainingMonths = (outstanding / loan.emi).ceil();
      if (remainingMonths < 1) remainingMonths = 1;
    }

    return {
      'applied': applied,
      'outstanding': outstanding,
      'remainingMonths': remainingMonths.toDouble(),
      'emi': loan.emi,
    };
  }

  /// Apply any payment: partial, full EMI, or extra.
  /// Keeps EMI fixed; recalculates remaining months from outstanding.
  Future<LoanModel> applyPayment({
    required int index,
    required LoanModel loan,
    required double amount,
  }) async {
    if (amount <= 0) {
      throw Exception('Enter an amount greater than zero.');
    }
    if (loan.status != 'Active' || loan.outstandingAmount <= 0) {
      throw Exception('This loan is already closed.');
    }

    final applied =
        amount > loan.outstandingAmount ? loan.outstandingAmount : amount;

    var outstandingAmount = loan.outstandingAmount - applied;
    var outstandingPrincipal =
        (loan.outstandingPrincipal - applied).clamp(0.0, double.infinity);
    var principalPaid = loan.principalPaid + applied;
    var nextEmiDate = loan.nextEmiDate;

    var kind = 'Custom payment';
    if (loan.emi > 0) {
      if (applied >= loan.emi && applied < loan.emi * 2) {
        kind = applied > loan.emi ? 'Full EMI + extra' : 'Full EMI';
        nextEmiDate = DateTime(
          nextEmiDate.year,
          nextEmiDate.month + 1,
          nextEmiDate.day,
        );
      } else if (applied < loan.emi) {
        kind = 'Partial payment';
      } else if (applied > loan.emi) {
        final cycles = (applied / loan.emi).floor();
        kind = cycles > 1
            ? '$cycles EMI cycles / advance'
            : 'Extra / advance payment';
        final advance = cycles.clamp(1, 120);
        nextEmiDate = DateTime(
          nextEmiDate.year,
          nextEmiDate.month + advance,
          nextEmiDate.day,
        );
      }
    }

    var remainingMonths = 0;
    if (outstandingAmount < 0.01) {
      outstandingAmount = 0;
      outstandingPrincipal = 0;
      remainingMonths = 0;
    } else if (loan.emi > 0) {
      remainingMonths = (outstandingAmount / loan.emi).ceil();
      if (remainingMonths < 1) remainingMonths = 1;
    } else {
      remainingMonths = loan.remainingMonths;
    }

    final now = DateTime.now();
    final note =
        '${now.day}/${now.month}/${now.year} - Paid ₹${applied.toStringAsFixed(2)} ($kind)';

    final updated = LoanModel(
      loanName: loan.loanName,
      loanType: loan.loanType,
      lenderName: loan.lenderName,
      status: remainingMonths <= 0 || outstandingAmount <= 0 ? 'Closed' : 'Active',
      principalAmount: loan.principalAmount,
      interestRate: loan.interestRate,
      tenureMonths: loan.tenureMonths,
      processingFee: loan.processingFee,
      gst: loan.gst,
      insurance: loan.insurance,
      documentationCharges: loan.documentationCharges,
      otherCharges: loan.otherCharges,
      chargesIncluded: loan.chargesIncluded,
      emi: loan.emi,
      totalCharges: loan.totalCharges,
      totalInterest: loan.totalInterest,
      totalRepayment: loan.totalRepayment,
      startDate: loan.startDate,
      emiDueDay: loan.emiDueDay,
      nextEmiDate: nextEmiDate,
      lastEmiPaidDate: now,
      principalPaid: principalPaid,
      interestPaid: loan.interestPaid,
      outstandingPrincipal: outstandingPrincipal.toDouble(),
      outstandingAmount: outstandingAmount,
      remainingMonths: remainingMonths < 0 ? 0 : remainingMonths,
      description: loan.description,
      paymentHistory: [...loan.paymentHistory, note],
    );

    await updateLoan(index, updated);
    return updated;
  }

  /// Flat history across all loans (newest first).
  List<Map<String, String>> allPaymentHistory() {
    final rows = <Map<String, String>>[];
    for (final loan in LoanBox.box.values) {
      for (final entry in loan.paymentHistory) {
        rows.add({
          'loan': loan.loanName,
          'lender': loan.lenderName,
          'entry': entry,
        });
      }
    }
    return rows.reversed.toList();
  }
}
