import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/budget_model.dart';

class BudgetDetailsPage extends StatelessWidget {
  final BudgetModel budget;

  const BudgetDetailsPage({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    return FosScaffold(
      title: 'Budget',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            emphasized: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  budget.category,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Remaining ₹${budget.remaining.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'Limit',
            value: '₹${budget.limit.toStringAsFixed(2)}',
            icon: Icons.flag_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Spent',
            value: '₹${budget.spent.toStringAsFixed(2)}',
            icon: Icons.shopping_bag_outlined,
            color: AppColors.coral,
          ),
        ],
      ),
    );
  }
}
