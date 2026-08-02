import 'dart:math';

import 'package:flutter/material.dart';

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

  final _processingFeeController = TextEditingController(text: "0");

  final _gstController = TextEditingController(text: "0");

  final _insuranceController = TextEditingController(text: "0");

  final _documentationController = TextEditingController(text: "0");

  final _otherChargesController = TextEditingController(text: "0");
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
    if (principal <= 0 || interest <= 0 || tenure <= 0) {
      return 0;
    }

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

    final interest = double.tryParse(_interestController.text) ?? 0;

    final tenure = int.tryParse(_tenureController.text) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter Loan Name.")));
      return;
    }

    if (lender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter Bank/Finance Company.")),
      );
      return;
    }

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Loan amount must be greater than zero.")),
      );
      return;
    }

    if (interest < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Interest rate cannot be negative.")),
      );
      return;
    }

    if (tenure <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tenure must be greater than zero.")),
      );
      return;
    }

    if (_emiDueDay < 1 || _emiDueDay > 31) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid EMI due day.")));
      return;
    }

    final emi = calculateEMI(amount, interest, tenure);

    final totalCharges =
        (double.tryParse(_processingFeeController.text) ?? 0) +
        (double.tryParse(_gstController.text) ?? 0) +
        (double.tryParse(_insuranceController.text) ?? 0) +
        (double.tryParse(_documentationController.text) ?? 0) +
        (double.tryParse(_otherChargesController.text) ?? 0);

    final loan = LoanModel(
      loanName: name,
      loanType: _loanTypeController.text.isEmpty
          ? "Personal Loan"
          : _loanTypeController.text,
      lenderName: lender,
      status: "Active",

      principalAmount: amount,
      interestRate: interest,
      tenureMonths: tenure,

      processingFee: double.tryParse(_processingFeeController.text) ?? 0,

      gst: double.tryParse(_gstController.text) ?? 0,

      insurance: double.tryParse(_insuranceController.text) ?? 0,

      documentationCharges: double.tryParse(_documentationController.text) ?? 0,

      otherCharges: double.tryParse(_otherChargesController.text) ?? 0,

      chargesIncluded: _chargesIncluded,

      emi: emi,

      totalCharges: totalCharges,

      totalInterest: (emi * tenure) - amount,

      totalRepayment: emi * tenure,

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

      outstandingAmount: (emi * tenure) + totalCharges,

      remainingMonths: tenure,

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
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: (_) {
          setState(() {});
        },
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Loan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Loan Preview",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text("EMI : ₹${emi.toStringAsFixed(2)}"),
                  Text("Total Charges : ₹${totalCharges.toStringAsFixed(2)}"),
                  Text("Total Interest : ₹${totalInterest.toStringAsFixed(2)}"),
                  Text("Total Payable : ₹${totalPayable.toStringAsFixed(2)}"),
                ],
              ),
            ),
            buildField(_nameController, 'Loan Name', TextInputType.text),
            buildField(_amountController, 'Loan Amount', TextInputType.number),
            DropdownButtonFormField<String>(
              initialValue: _loanTypeController.text.isEmpty
                  ? "Personal Loan"
                  : _loanTypeController.text,
              decoration: const InputDecoration(
                labelText: "Loan Type",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: "Personal Loan",
                  child: Text("Personal Loan"),
                ),
                DropdownMenuItem(value: "Home Loan", child: Text("Home Loan")),
                DropdownMenuItem(value: "Car Loan", child: Text("Car Loan")),
                DropdownMenuItem(
                  value: "Education Loan",
                  child: Text("Education Loan"),
                ),
                DropdownMenuItem(value: "Gold Loan", child: Text("Gold Loan")),
                DropdownMenuItem(
                  value: "Business Loan",
                  child: Text("Business Loan"),
                ),
              ],
              onChanged: (value) {
                _loanTypeController.text = value!;
                setState(() {});
              },
            ),
            buildField(
              _lenderController,
              'Bank/Finance Company',
              TextInputType.text,
            ),
            buildField(
              _interestController,
              'Interest Rate (%)',
              TextInputType.number,
            ),
            buildField(
              _tenureController,
              'Tenure (Months)',
              TextInputType.number,
            ),
            buildField(
              _processingFeeController,
              'Processing Fee',
              TextInputType.number,
            ),

            buildField(_gstController, 'GST', TextInputType.number),

            buildField(_insuranceController, 'Insurance', TextInputType.number),

            buildField(
              _documentationController,
              'Documentation Charges',
              TextInputType.number,
            ),

            buildField(
              _otherChargesController,
              'Other Charges',
              TextInputType.number,
            ),
            buildField(
              _descriptionController,
              'Description',
              TextInputType.multiline,
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Loan Start Date"),
              subtitle: Text(
                "${_loanStartDate.day}/${_loanStartDate.month}/${_loanStartDate.year}",
              ),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _loanStartDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );

                if (picked != null) {
                  setState(() {
                    _loanStartDate = picked;
                  });
                }
              },
            ),

            DropdownButtonFormField<int>(
              initialValue: _emiDueDay,
              decoration: const InputDecoration(
                labelText: "EMI Due Day",
                border: OutlineInputBorder(),
              ),
              items: List.generate(
                31,
                (index) => DropdownMenuItem(
                  value: index + 1,
                  child: Text("${index + 1}"),
                ),
              ),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _emiDueDay = value;
                  });
                }
              },
            ),

            const SizedBox(height: 15),
            SwitchListTile(
              title: const Text("Include Charges in Loan"),
              value: _chargesIncluded,
              onChanged: (value) {
                setState(() {
                  _chargesIncluded = value;
                });
              },
            ),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Loan Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),

                    ListTile(
                      title: const Text("Monthly EMI"),
                      trailing: Text("₹${emi.toStringAsFixed(2)}"),
                    ),

                    ListTile(
                      title: const Text("Total Charges"),
                      trailing: Text("₹${totalCharges.toStringAsFixed(2)}"),
                    ),

                    ListTile(
                      title: const Text("Total Interest"),
                      trailing: Text("₹${totalInterest.toStringAsFixed(2)}"),
                    ),

                    ListTile(
                      title: const Text("Total Payable"),
                      trailing: Text("₹${totalPayable.toStringAsFixed(2)}"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveLoan,
                child: const Text('Save Loan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
