import 'package:flutter/material.dart';

class BudgetCard extends StatelessWidget {
  final String title;
  final double remaining;

  const BudgetCard({super.key, required this.title, required this.remaining});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.wallet),
        title: Text(title),
        trailing: Text(
          "₹${remaining.toStringAsFixed(2)}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
