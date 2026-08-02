import 'dart:math';

class LoanCalculator {
  static double totalCharges({
    required double processingFee,
    required double gst,
    required double insurance,
    required double documentationCharges,
    required double otherCharges,
  }) {
    return processingFee +
        gst +
        insurance +
        documentationCharges +
        otherCharges;
  }

  static double financedAmount({
    required double principal,
    required double charges,
    required bool chargesIncluded,
  }) {
    return chargesIncluded
        ? principal + charges
        : principal;
  }

  static double calculateEmi({
    required double principal,
    required double annualInterest,
    required int tenureMonths,
  }) {
    final monthlyRate = annualInterest / 12 / 100;

    if (monthlyRate == 0) {
      return principal / tenureMonths;
    }

    return principal *
        monthlyRate *
        pow(1 + monthlyRate, tenureMonths) /
        (pow(1 + monthlyRate, tenureMonths) - 1);
  }

  static double totalRepayment({
    required double emi,
    required int tenureMonths,
  }) {
    return emi * tenureMonths;
  }

  static double totalInterest({
    required double repayment,
    required double financedAmount,
  }) {
    return repayment - financedAmount;
  }
}