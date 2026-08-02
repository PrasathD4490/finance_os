import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../database/models/loan_model.dart';
import '../../../../services/loan_service.dart';
import '../../../../core/calculations/loan_calculator.dart';
class EditLoanPage extends StatefulWidget {
  final int index;
  final LoanModel loan;

  const EditLoanPage({
    super.key,
    required this.index,
    required this.loan,
  });

  @override
  State<EditLoanPage> createState() => _EditLoanPageState();
}

class _EditLoanPageState extends State<EditLoanPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _interestController;
  late final TextEditingController _tenureController;

  final LoanService _loanService = LoanService();

  @override
void initState() {
  super.initState();

  _nameController =
      TextEditingController(text: widget.loan.loanName);

  _amountController =
      TextEditingController(
    text: widget.loan.principalAmount.toString(),
  );

  _interestController =
      TextEditingController(
    text: widget.loan.interestRate.toString(),
  );

  _tenureController =
      TextEditingController(
    text: widget.loan.tenureMonths.toString(),
  );
}

  double calculateEMI(
    double principal,
    double annualRate,
    int months,
  ) {
    double monthlyRate = annualRate / 12 / 100;

    return principal *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);
  }

  Future<void> updateLoan() async {
  final amount =
      double.tryParse(_amountController.text) ?? 0;

  final interest =
      double.tryParse(_interestController.text) ?? 0;

  final tenure =
      int.tryParse(_tenureController.text) ?? 0;

  final emi = LoanCalculator.calculateEmi(
    principal: amount,
    annualInterest: interest,
    tenureMonths: tenure,
  );

  final updatedLoan = LoanModel(
    loanName: _nameController.text,
    loanType: widget.loan.loanType,
    lenderName: widget.loan.lenderName,
    status: widget.loan.status,
    principalAmount: amount,
    interestRate: interest,
    tenureMonths: tenure,
    processingFee: widget.loan.processingFee,
    gst: widget.loan.gst,
    insurance: widget.loan.insurance,
    documentationCharges:
        widget.loan.documentationCharges,
    otherCharges: widget.loan.otherCharges,
    chargesIncluded:
        widget.loan.chargesIncluded,
    emi: emi,
    totalCharges: widget.loan.totalCharges,
    totalInterest:
        LoanCalculator.totalInterest(
      repayment: LoanCalculator.totalRepayment(
        emi: emi,
        tenureMonths: tenure,
      ),
      financedAmount:
          widget.loan.outstandingPrincipal,
    ),
    totalRepayment:
        LoanCalculator.totalRepayment(
      emi: emi,
      tenureMonths: tenure,
    ),
    startDate: widget.loan.startDate,
    emiDueDay: widget.loan.emiDueDay,
    nextEmiDate: widget.loan.nextEmiDate,
    lastEmiPaidDate:
        widget.loan.lastEmiPaidDate,
    principalPaid:
        widget.loan.principalPaid,
    interestPaid:
        widget.loan.interestPaid,
    outstandingPrincipal: amount,
    outstandingAmount:
        LoanCalculator.totalRepayment(
      emi: emi,
      tenureMonths: tenure,
    ),
    remainingMonths: tenure,
    description: widget.loan.description,
paymentHistory: widget.loan.paymentHistory,
  );

  await _loanService.updateLoan(
    widget.index,
    updatedLoan,
  );

  if (mounted) {
    Navigator.pop(context);
  }
}

  Widget field(
    TextEditingController controller,
    String label,
    TextInputType type,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _interestController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Loan"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            field(
              _nameController,
              "Loan Name",
              TextInputType.text,
            ),
            field(
              _amountController,
              "Loan Amount",
              TextInputType.number,
            ),
            field(
              _interestController,
              "Interest Rate",
              TextInputType.number,
            ),
            field(
              _tenureController,
              "Tenure (Months)",
              TextInputType.number,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: updateLoan,
                child: const Text("Update Loan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}