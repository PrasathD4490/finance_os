import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/budget_model.dart';
import '../../../../services/budget_service.dart';

class AddBudgetPage extends StatefulWidget {
  const AddBudgetPage({super.key});

  @override
  State<AddBudgetPage> createState() => _AddBudgetPageState();
}

class _AddBudgetPageState extends State<AddBudgetPage> {
  final categoryController = TextEditingController();
  final limitController = TextEditingController();
  final BudgetService service = BudgetService();

  Future<void> saveBudget() async {
    final category = categoryController.text.trim();
    final limit = double.tryParse(limitController.text);

    if (category.isEmpty || limit == null || limit <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid category and limit.'),
        ),
      );
      return;
    }

    await service.addBudget(
      BudgetModel(category: category, limit: limit, spent: 0),
    );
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
    return FosScaffold(
      title: 'Add budget',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: limitController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Budget limit'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(label: 'Save', onPressed: saveBudget),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
