import 'package:flutter/material.dart';

import '../../../../database/models/budget_model.dart';

class BudgetDetailsPage
    extends StatelessWidget {
  final BudgetModel budget;

  const BudgetDetailsPage({
    super.key,
    required this.budget,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Budget")),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          ListTile(
            title:
                const Text("Category"),
            trailing:
                Text(budget.category),
          ),
          ListTile(
            title:
                const Text("Limit"),
            trailing: Text(
                "₹${budget.limit}"),
          ),
          ListTile(
            title:
                const Text("Spent"),
            trailing: Text(
                "₹${budget.spent}"),
          ),
          ListTile(
            title: const Text(
                "Remaining"),
            trailing: Text(
                "₹${budget.remaining.toStringAsFixed(2)}"),
          ),
        ],
      ),
    );
  }
}