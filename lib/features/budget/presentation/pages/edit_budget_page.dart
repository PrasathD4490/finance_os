import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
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
  State<EditBudgetPage> createState() => _EditBudgetPageState();
}

class _EditBudgetPageState extends State<EditBudgetPage> {
  late TextEditingController category;
  late TextEditingController limit;
  final BudgetService service = BudgetService();

  @override
  void initState() {
    super.initState();
    category = TextEditingController(text: widget.budget.category);
    limit = TextEditingController(text: widget.budget.limit.toString());
  }

  Future<void> update() async {
    final categoryText = category.text.trim();
    final limitValue = double.tryParse(limit.text);

    if (categoryText.isEmpty || limitValue == null || limitValue <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid category and limit.'),
        ),
      );
      return;
    }

    await service.updateBudget(
      widget.index,
      BudgetModel(
        category: categoryText,
        limit: limitValue,
        spent: widget.budget.spent,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    category.dispose();
    limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FosScaffold(
      title: 'Edit budget',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: limit,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Limit'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(label: 'Update budget', onPressed: update),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
