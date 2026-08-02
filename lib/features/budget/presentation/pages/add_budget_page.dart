import 'package:flutter/material.dart';

import '../../../../database/models/budget_model.dart';
import '../../../../services/budget_service.dart';

class AddBudgetPage extends StatefulWidget {
  const AddBudgetPage({super.key});

  @override
  State<AddBudgetPage> createState() =>
      _AddBudgetPageState();
}

class _AddBudgetPageState
    extends State<AddBudgetPage> {
  final categoryController =
      TextEditingController();

  final limitController =
      TextEditingController();

  final BudgetService service =
      BudgetService();

  Future<void> saveBudget() async {
    final budget = BudgetModel(
      category: categoryController.text,
      limit: double.parse(limitController.text),
      spent: 0,
    );

    await service.addBudget(budget);

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    categoryController.dispose();
    limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Add Budget")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: "Category",
              ),
            ),
            TextField(
              controller: limitController,
              keyboardType:
                  TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Budget Limit",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveBudget,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}