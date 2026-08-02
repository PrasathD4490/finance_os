import 'package:flutter/material.dart';

import '../../../../database/models/transaction_model.dart';

class TransactionDetailsPage
    extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionDetailsPage({
    super.key,
    required this.transaction,
  });

  Widget tile(
      String title,
      String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Transaction"),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                      20),
              child: Column(
                children: [
                  Icon(
                    transaction.isIncome
                        ? Icons
                            .arrow_downward
                        : Icons
                            .arrow_upward,
                    size: 70,
                    color: transaction
                            .isIncome
                        ? Colors.green
                        : Colors.red,
                  ),
                  const SizedBox(
                      height: 15),
                  Text(
                    transaction.title,
                    style:
                        const TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          tile(
            "Amount",
            "₹${transaction.amount.toStringAsFixed(2)}",
          ),

          tile(
            "Type",
            transaction.isIncome
                ? "Income"
                : "Expense",
          ),

          tile(
            "Category",
            transaction.category,
          ),

          tile(
            "Date",
            "${transaction.date.day}/${transaction.date.month}/${transaction.date.year}",
          ),
        ],
      ),
    );
  }
}