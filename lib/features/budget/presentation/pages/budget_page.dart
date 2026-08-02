import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/budget_box.dart';
import '../../../../database/models/budget_model.dart';
import '../../../../services/budget_service.dart';
import 'add_budget_page.dart';
import 'budget_details_page.dart';
import 'edit_budget_page.dart';

class BudgetPage extends StatelessWidget {
  BudgetPage({super.key});

  final BudgetService service =
      BudgetService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Budgets")),
      body: ValueListenableBuilder(
        valueListenable:
            BudgetBox.box.listenable(),
        builder: (_, box, _) {
          final List<BudgetModel> budgets =
              box.values.toList();

          if (budgets.isEmpty) {
            return const Center(
              child: Text("No Budgets"),
            );
          }

          return ListView.builder(
            itemCount: budgets.length,
            itemBuilder: (_, index) {
              final budget = budgets[index];

              return ListTile(
                title: Text(budget.category),
                subtitle: Text(
                    "Remaining ₹${budget.remaining.toStringAsFixed(2)}"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BudgetDetailsPage(
                        budget: budget,
                      ),
                    ),
                  );
                },
                onLongPress: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EditBudgetPage(
                        index: index,
                        budget: budget,
                      ),
                    ),
                  );
                },
                trailing: IconButton(
                  icon:
                      const Icon(Icons.delete),
                  onPressed: () =>
                      service.deleteBudget(
                          index),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton:
          FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddBudgetPage(),
            ),
          );
        },
      ),
    );
  }
}