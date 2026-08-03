import 'package:flutter/material.dart';

import '../../../../core/calculations/loan_calculator.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/loan_service.dart';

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
    _amountController = TextEditingController(
      text: widget.loan.principalAmount.toString(),
    );
    _interestController = TextEditingController(
      text: widget.loan.interestRate.toString(),
    );
    _tenureController = TextEditingController(
      text: widget.loan.tenureMonths.toString(),
    );
  }

  Future<void> updateLoan() async {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final interest = double.tryParse(_interestController.text) ?? 0;
    final tenure = int.tryParse(_tenureController.text) ?? 0;

    if (amount <= 0 || interest <= 0 || tenure <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid amount, interest, and tenure.'),
        ),
      );
      return;
    }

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
      documentationCharges: widget.loan.documentationCharges,
      otherCharges: widget.loan.otherCharges,
      chargesIncluded: widget.loan.chargesIncluded,
      emi: emi,
      totalCharges: widget.loan.totalCharges,
      totalInterest: LoanCalculator.totalInterest(
        repayment: LoanCalculator.totalRepayment(
          emi: emi,
          tenureMonths: tenure,
        ),
        financedAmount: widget.loan.outstandingPrincipal,
      ),
      totalRepayment: LoanCalculator.totalRepayment(
        emi: emi,
        tenureMonths: tenure,
      ),
      startDate: widget.loan.startDate,
      emiDueDay: widget.loan.emiDueDay,
      nextEmiDate: widget.loan.nextEmiDate,
      lastEmiPaidDate: widget.loan.lastEmiPaidDate,
      principalPaid: widget.loan.principalPaid,
      interestPaid: widget.loan.interestPaid,
      outstandingPrincipal: amount,
      outstandingAmount: LoanCalculator.totalRepayment(
        emi: emi,
        tenureMonths: tenure,
      ),
      remainingMonths: tenure,
      description: widget.loan.description,
      paymentHistory: widget.loan.paymentHistory,
    );

    await _loanService.updateLoan(widget.index, updatedLoan);
    if (mounted) Navigator.pop(context);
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
    return FosScaffold(
      title: 'Edit loan',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Loan name'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Loan amount'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _interestController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Interest rate'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _tenureController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Tenure (months)'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: 'Update loan',
                  onPressed: updateLoan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
