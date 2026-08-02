import 'package:flutter/material.dart';

import '../../../../database/models/loan_model.dart';

import '../../../../services/loan_service.dart';

class LoanDetailsPage extends StatelessWidget {
  Future<void> payEmi(BuildContext context) async {
    if (loan.remainingMonths <= 0) {
      return;
    }

    final updatedLoan = LoanModel(
      loanName: loan.loanName,
      loanType: loan.loanType,
      lenderName: loan.lenderName,
      status: loan.remainingMonths == 1 ? "Closed" : "Active",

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

      nextEmiDate: DateTime(
        loan.nextEmiDate.year,
        loan.nextEmiDate.month + 1,
        loan.nextEmiDate.day,
      ),

      lastEmiPaidDate: DateTime.now(),

      principalPaid: loan.principalPaid + loan.emi,

      interestPaid: loan.interestPaid,

      outstandingPrincipal: loan.outstandingPrincipal - loan.emi,

      outstandingAmount: loan.outstandingAmount - loan.emi,

      remainingMonths: loan.remainingMonths - 1,

      description: loan.description,

      paymentHistory: [
        ...loan.paymentHistory,
        "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} - EMI ₹${loan.emi.toStringAsFixed(2)} Paid",
      ],
    );

    await LoanService().updateLoan(index, updatedLoan);

    if (context.mounted) {
      Navigator.pop(context, true);
    }
  }

  final int index;
  final LoanModel loan;

  const LoanDetailsPage({super.key, required this.index, required this.loan});

  Widget detailTile(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loan Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.account_balance, size: 70),
                  const SizedBox(height: 15),
                  Text(
                    loan.loanName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    loan.lenderName,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          detailTile("Loan Type", loan.loanType),

          Card(
            child: ListTile(
              title: const Text("Status"),
              trailing: Chip(
                label: Text(
                  loan.status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: loan.status == "Active"
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),

          detailTile(
            "Principal Amount",
            "₹${loan.principalAmount.toStringAsFixed(2)}",
          ),

          detailTile(
            "Interest Rate",
            "${loan.interestRate.toStringAsFixed(2)} %",
          ),

          detailTile("Tenure", "${loan.tenureMonths} Months"),

          detailTile("Monthly EMI", "₹${loan.emi.toStringAsFixed(2)}"),

          detailTile(
            "Total Charges",
            "₹${loan.totalCharges.toStringAsFixed(2)}",
          ),

          detailTile(
            "Total Interest",
            "₹${loan.totalInterest.toStringAsFixed(2)}",
          ),

          detailTile(
            "Total Repayment",
            "₹${loan.totalRepayment.toStringAsFixed(2)}",
          ),

          detailTile(
            "Outstanding Principal",
            "₹${loan.outstandingPrincipal.toStringAsFixed(2)}",
          ),

          detailTile(
            "Outstanding Amount",
            "₹${loan.outstandingAmount.toStringAsFixed(2)}",
          ),

          detailTile("Remaining Months", "${loan.remainingMonths}"),
          const SizedBox(height: 10),

          LinearProgressIndicator(
            value:
                (loan.tenureMonths - loan.remainingMonths) / loan.tenureMonths,
          ),

          const SizedBox(height: 5),

          Text(
            "${loan.tenureMonths - loan.remainingMonths} / ${loan.tenureMonths} EMI Paid",
            textAlign: TextAlign.center,
          ),

          detailTile("EMI Due Day", "${loan.emiDueDay}"),

          detailTile(
            "Description",
            loan.description.isEmpty ? "-" : loan.description,
          ),
          const SizedBox(height: 20),

          const Text(
            "Payment History",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          if (loan.paymentHistory.isEmpty)
            const Card(child: ListTile(title: Text("No EMI payments yet")))
          else
            ...loan.paymentHistory.reversed.map(
              (payment) => Card(
                child: ListTile(
                  leading: const Icon(Icons.payments),
                  title: Text(payment),
                ),
              ),
            ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.payment),
              label: const Text("Pay EMI"),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("Pay EMI"),
                      content: Text(
                        "Pay EMI of ₹${loan.emi.toStringAsFixed(2)}?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(context);

                            await payEmi(context);
                          },
                          child: const Text("Pay"),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
