import 'dart:math';

import 'package:flutter/material.dart';

class EMIPage extends StatefulWidget {
  const EMIPage({super.key});

  @override
  State<EMIPage> createState() => _EMIPageState();
}

class _EMIPageState extends State<EMIPage> {
  final amountController = TextEditingController();
  final interestController = TextEditingController();
  final tenureController = TextEditingController();

  double emi = 0;
  double totalInterest = 0;
  double totalPayment = 0;

  void calculateEMI() {
    final principal =
        double.tryParse(amountController.text) ?? 0;

    final annualRate =
        double.tryParse(interestController.text) ?? 0;

    final months =
        int.tryParse(tenureController.text) ?? 0;

    if (principal <= 0 ||
        annualRate <= 0 ||
        months <= 0) {
      return;
    }

    final monthlyRate = annualRate / 12 / 100;

    emi = principal *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);

    totalPayment = emi * months;
    totalInterest = totalPayment - principal;

    setState(() {});
  }

  Widget inputField(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget resultCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    interestController.dispose();
    tenureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("EMI Calculator"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          inputField(
            amountController,
            "Loan Amount",
          ),
          inputField(
            interestController,
            "Interest Rate (%)",
          ),
          inputField(
            tenureController,
            "Tenure (Months)",
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: calculateEMI,
            child: const Text("Calculate EMI"),
          ),
          const SizedBox(height: 25),
          resultCard(
            "Monthly EMI",
            "₹${emi.toStringAsFixed(2)}",
            Icons.payments,
          ),
          resultCard(
            "Total Interest",
            "₹${totalInterest.toStringAsFixed(2)}",
            Icons.trending_up,
          ),
          resultCard(
            "Total Payment",
            "₹${totalPayment.toStringAsFixed(2)}",
            Icons.account_balance_wallet,
          ),
        ],
      ),
    );
  }
}