import 'package:flutter/material.dart';

import '../../../../database/models/budget_model.dart';
import '../../../../services/budget_service.dart';

class EditBudgetPage extends StatefulWidget {
  final int index;
  final BudgetModel budget;

  const EditBudgetPage({
    super.key,
    required this.index,
    required this.budget,
  });

  @override
  State<EditBudgetPage> createState() =>
      _EditBudgetPageState();
}

class _EditBudgetPageState
    extends State<EditBudgetPage> {
  late TextEditingController category;
  late TextEditingController limit;

  final BudgetService service =
      BudgetService();

  @override
  void initState() {
    super.initState();

    category = TextEditingController(
        text: widget.budget.category);

    limit = TextEditingController(
        text: widget.budget.limit
            .toString());
  }

  Future<void> update() async {
    await service.updateBudget(
      widget.index,
      BudgetModel(
        category: category.text,
        limit: double.parse(limit.text),
        spent: widget.budget.spent,
      ),
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Edit Budget")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: category),
            TextField(
              controller: limit,
              keyboardType:
                  TextInputType.number,
            ),
            ElevatedButton(
              onPressed: update,
              child:
                  const Text("Update Budget"),
            ),
          ],
        ),
      ),
    );
  }
}