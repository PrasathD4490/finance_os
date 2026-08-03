import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/budget_box.dart';
import '../../../../database/models/budget_model.dart';
import '../../../../services/budget_service.dart';
import 'add_budget_page.dart';
import 'budget_details_page.dart';
import 'edit_budget_page.dart';

class BudgetPage extends StatelessWidget {
  BudgetPage({super.key});

  final BudgetService service = BudgetService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Budgets',
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.push(context, fosRoute(const AddBudgetPage())),
        child: const Icon(Icons.add_rounded),
      ),
      body: ValueListenableBuilder(
        valueListenable: BudgetBox.box.listenable(),
        builder: (_, box, _) {
          final List<BudgetModel> budgets = box.values.toList();

          if (budgets.isEmpty) {
            return Center(
              child: Text('No budgets yet', style: theme.textTheme.titleMedium),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: budgets.length,
            itemBuilder: (_, index) {
              final budget = budgets[index];

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                onTap: () {
                  Navigator.push(
                    context,
                    fosRoute(BudgetDetailsPage(budget: budget)),
                  );
                },
                child: Row(
                  children: [
                    FosIconBadge(
                      icon: Icons.pie_chart_outline_rounded,
                      color: AppColors.inkSoft,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            budget.category,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            'Remaining ₹${budget.remaining.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        Navigator.push(
                          context,
                          fosRoute(
                            EditBudgetPage(index: index, budget: budget),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => service.deleteBudget(index),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
