import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/goal_box.dart';
import '../../../../database/models/goal_model.dart';
import '../../../../services/goal_service.dart';
import 'add_goal_page.dart';
import 'edit_goal_page.dart';
import 'goal_details_page.dart';

class GoalPage extends StatelessWidget {
  GoalPage({super.key});

  final GoalService service = GoalService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Goals',
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, fosRoute(const AddGoalPage())),
        child: const Icon(Icons.add_rounded),
      ),
      body: ValueListenableBuilder(
        valueListenable: GoalBox.box.listenable(),
        builder: (_, box, _) {
          final List<GoalModel> goals = box.values.toList();

          if (goals.isEmpty) {
            return Center(
              child: Text('No goals yet', style: theme.textTheme.titleMedium),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: goals.length,
            itemBuilder: (_, index) {
              final goal = goals[index];
              final progress = goal.progress.isNaN || goal.progress.isInfinite
                  ? 0.0
                  : goal.progress.clamp(0.0, 1.0);

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                onTap: () {
                  Navigator.push(
                    context,
                    fosRoute(GoalDetailsPage(goal: goal)),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            goal.title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              fosRoute(
                                EditGoalPage(index: index, goal: goal),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => service.deleteGoal(index),
                        ),
                      ],
                    ),
                    Text(
                      'Saved ₹${goal.savedAmount.toStringAsFixed(2)} / ₹${goal.targetAmount.toStringAsFixed(2)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: AppColors.line.withValues(alpha: 0.5),
                        color: AppColors.mint,
                      ),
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
