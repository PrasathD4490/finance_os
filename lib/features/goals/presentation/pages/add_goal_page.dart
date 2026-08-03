import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/goal_model.dart';
import '../../../../services/goal_service.dart';

class AddGoalPage extends StatefulWidget {
  const AddGoalPage({super.key});

  @override
  State<AddGoalPage> createState() => _AddGoalPageState();
}

class _AddGoalPageState extends State<AddGoalPage> {
  final titleController = TextEditingController();
  final targetController = TextEditingController();
  final GoalService service = GoalService();
  DateTime targetDate = DateTime.now();

  Future<void> saveGoal() async {
    final title = titleController.text.trim();
    final targetAmount = double.tryParse(targetController.text);

    if (title.isEmpty || targetAmount == null || targetAmount <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid goal title and target.'),
        ),
      );
      return;
    }

    await service.addGoal(
      GoalModel(
        title: title,
        targetAmount: targetAmount,
        savedAmount: 0,
        targetDate: targetDate,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    titleController.dispose();
    targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FosScaffold(
      title: 'Add goal',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Goal title'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Target amount'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(label: 'Save goal', onPressed: saveGoal),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
