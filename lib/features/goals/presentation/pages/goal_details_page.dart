import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/goal_model.dart';

class GoalDetailsPage extends StatelessWidget {
  final GoalModel goal;

  const GoalDetailsPage({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {
    final progress = goal.progress.isNaN || goal.progress.isInfinite
        ? 0.0
        : goal.progress.clamp(0.0, 1.0);

    return FosScaffold(
      title: 'Goal details',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            emphasized: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(progress * 100).toStringAsFixed(1)}% complete',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'Target',
            value: '₹${goal.targetAmount.toStringAsFixed(2)}',
            icon: Icons.flag_rounded,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Saved',
            value: '₹${goal.savedAmount.toStringAsFixed(2)}',
            icon: Icons.savings_outlined,
            color: AppColors.mint,
          ),
        ],
      ),
    );
  }
}
