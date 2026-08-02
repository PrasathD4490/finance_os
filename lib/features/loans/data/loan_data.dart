import '../model/loan.dart';

class LoanData {
  static List<Loan> loans = [
    Loan(
      name: "Home Loan",
      amount: 1850000,
      interest: 8.5,
      tenure: 20,
      emi: 18500,
    ),
    Loan(
      name: "Car Loan",
      amount: 520000,
      interest: 9.2,
      tenure: 5,
      emi: 11800,
    ),
  ];
}