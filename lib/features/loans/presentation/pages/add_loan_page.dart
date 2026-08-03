import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/loan_service.dart';

class AddLoanPage extends StatefulWidget {
  const AddLoanPage({super.key});

  @override
  State<AddLoanPage> createState() => _AddLoanPageState();
}

class _AddLoanPageState extends State<AddLoanPage> {
  final _nameController = TextEditingController();
  final _loanTypeController = TextEditingController();
  final _lenderController = TextEditingController();
  final _amountController = TextEditingController();
  final _interestController = TextEditingController();
  final _tenureController = TextEditingController();
  final _processingFeeController = TextEditingController(text: '0');
  final _gstController = TextEditingController(text: '0');
  final _insuranceController = TextEditingController(text: '0');
  final _documentationController = TextEditingController(text: '0');
  final _otherChargesController = TextEditingController(text: '0');
  final _descriptionController = TextEditingController();
  final LoanService _loanService = LoanService();
  bool _chargesIncluded = true;
  DateTime _loanStartDate = DateTime.now();
  int _emiDueDay = 1;

  double calculateEMI(double principal, double annualRate, int months) {
    double monthlyRate = annualRate / 12 / 100;
    return principal *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);
  }

  double get principal => double.tryParse(_amountController.text) ?? 0;
  double get interest => double.tryParse(_interestController.text) ?? 0;
  int get tenure => int.tryParse(_tenureController.text) ?? 0;

  double get emi {
    if (principal <= 0 || interest <= 0 || tenure <= 0) return 0;
    return calculateEMI(principal, interest, tenure);
  }

  double get totalCharges =>
      (double.tryParse(_processingFeeController.text) ?? 0) +
      (double.tryParse(_gstController.text) ?? 0) +
      (double.tryParse(_insuranceController.text) ?? 0) +
      (double.tryParse(_documentationController.text) ?? 0) +
      (double.tryParse(_otherChargesController.text) ?? 0);

  double get totalInterest => (emi * tenure) - principal;
  double get totalPayable => (emi * tenure) + totalCharges;

  Future<void> saveLoan() async {
    final name = _nameController.text.trim();
    final lender = _lenderController.text.trim();
    final amount = double.tryParse(_amountController.text) ?? 0;
    final interestValue = double.tryParse(_interestController.text) ?? 0;
    final tenureValue = int.tryParse(_tenureController.text) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Loan Name.')),
      );
      return;
    }
    if (lender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Bank/Finance Company.')),
      );
      return;
    }
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Loan amount must be greater than zero.')),
      );
      return;
    }
    if (interestValue < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Interest rate cannot be negative.')),
      );
      return;
    }
    if (tenureValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tenure must be greater than zero.')),
      );
      return;
    }
    if (_emiDueDay < 1 || _emiDueDay > 31) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid EMI due day.')),
      );
      return;
    }

    final emiValue = calculateEMI(amount, interestValue, tenureValue);
    final charges =
        (double.tryParse(_processingFeeController.text) ?? 0) +
        (double.tryParse(_gstController.text) ?? 0) +
        (double.tryParse(_insuranceController.text) ?? 0) +
        (double.tryParse(_documentationController.text) ?? 0) +
        (double.tryParse(_otherChargesController.text) ?? 0);

    final loan = LoanModel(
      loanName: name,
      loanType: _loanTypeController.text.isEmpty
          ? 'Personal Loan'
          : _loanTypeController.text,
      lenderName: lender,
      status: 'Active',
      principalAmount: amount,
      interestRate: interestValue,
      tenureMonths: tenureValue,
      processingFee: double.tryParse(_processingFeeController.text) ?? 0,
      gst: double.tryParse(_gstController.text) ?? 0,
      insurance: double.tryParse(_insuranceController.text) ?? 0,
      documentationCharges:
          double.tryParse(_documentationController.text) ?? 0,
      otherCharges: double.tryParse(_otherChargesController.text) ?? 0,
      chargesIncluded: _chargesIncluded,
      emi: emiValue,
      totalCharges: charges,
      totalInterest: (emiValue * tenureValue) - amount,
      totalRepayment: emiValue * tenureValue,
      startDate: _loanStartDate,
      emiDueDay: _emiDueDay,
      nextEmiDate: DateTime(
        _loanStartDate.year,
        _loanStartDate.month,
        _emiDueDay,
      ),
      lastEmiPaidDate: null,
      principalPaid: 0,
      interestPaid: 0,
      outstandingPrincipal: amount,
      outstandingAmount: (emiValue * tenureValue) + charges,
      remainingMonths: tenureValue,
      description: _descriptionController.text,
      paymentHistory: [],
    );

    await _loanService.addLoan(loan);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _loanTypeController.dispose();
    _lenderController.dispose();
    _amountController.dispose();
    _interestController.dispose();
    _tenureController.dispose();
    _processingFeeController.dispose();
    _gstController.dispose();
    _insuranceController.dispose();
    _documentationController.dispose();
    _otherChargesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Widget buildField(
    TextEditingController controller,
    String label,
    TextInputType keyboardType,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Add loan',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            emphasized: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Loan preview',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'EMI  ₹${emi.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                Text(
                  'Charges  ₹${totalCharges.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                Text(
                  'Interest  ₹${totalInterest.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                Text(
                  'Payable  ₹${totalPayable.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosSurface(
            child: Column(
              children: [
                buildField(_nameController, 'Loan name', TextInputType.text),
                buildField(
                  _amountController,
                  'Loan amount',
                  TextInputType.number,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _loanTypeController.text.isEmpty
                      ? 'Personal Loan'
                      : _loanTypeController.text,
                  decoration: const InputDecoration(labelText: 'Loan type'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Personal Loan',
                      child: Text('Personal Loan'),
                    ),
                    DropdownMenuItem(
                      value: 'Home Loan',
                      child: Text('Home Loan'),
                    ),
                    DropdownMenuItem(
                      value: 'Car Loan',
                      child: Text('Car Loan'),
                    ),
                    DropdownMenuItem(
                      value: 'Education Loan',
                      child: Text('Education Loan'),
                    ),
                    DropdownMenuItem(
                      value: 'Gold Loan',
                      child: Text('Gold Loan'),
                    ),
                    DropdownMenuItem(
                      value: 'Business Loan',
                      child: Text('Business Loan'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) _loanTypeController.text = value;
                    setState(() {});
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                buildField(
                  _lenderController,
                  'Bank / finance company',
                  TextInputType.text,
                ),
                buildField(
                  _interestController,
                  'Interest rate (%)',
                  TextInputType.number,
                ),
                buildField(
                  _tenureController,
                  'Tenure (months)',
                  TextInputType.number,
                ),
                buildField(
                  _processingFeeController,
                  'Processing fee',
                  TextInputType.number,
                ),
                buildField(_gstController, 'GST', TextInputType.number),
                buildField(
                  _insuranceController,
                  'Insurance',
                  TextInputType.number,
                ),
                buildField(
                  _documentationController,
                  'Documentation charges',
                  TextInputType.number,
                ),
                buildField(
                  _otherChargesController,
                  'Other charges',
                  TextInputType.number,
                ),
                buildField(
                  _descriptionController,
                  'Description',
                  TextInputType.multiline,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Loan start date'),
                  subtitle: Text(
                    '${_loanStartDate.day}/${_loanStartDate.month}/${_loanStartDate.year}',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _loanStartDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _loanStartDate = picked);
                    }
                  },
                ),
                DropdownButtonFormField<int>(
                  initialValue: _emiDueDay,
                  decoration: const InputDecoration(labelText: 'EMI due day'),
                  items: List.generate(
                    31,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1}'),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _emiDueDay = value);
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include charges in loan'),
                  value: _chargesIncluded,
                  onChanged: (value) {
                    setState(() => _chargesIncluded = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Loan summary', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                FosMetricTile(
                  label: 'Monthly EMI',
                  value: '₹${emi.toStringAsFixed(2)}',
                  icon: Icons.calendar_month_outlined,
                  color: AppColors.brass,
                ),
                FosMetricTile(
                  label: 'Total charges',
                  value: '₹${totalCharges.toStringAsFixed(2)}',
                  icon: Icons.receipt_long_outlined,
                  color: AppColors.coral,
                ),
                FosMetricTile(
                  label: 'Total interest',
                  value: '₹${totalInterest.toStringAsFixed(2)}',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.coral,
                ),
                FosMetricTile(
                  label: 'Total payable',
                  value: '₹${totalPayable.toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.mint,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosPrimaryButton(label: 'Save loan', onPressed: saveLoan),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
