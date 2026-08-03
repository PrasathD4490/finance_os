import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/goal_model.dart';
import '../../../../services/goal_service.dart';

class EditGoalPage extends StatefulWidget {
  final int index;
  final GoalModel goal;

  const EditGoalPage({
    super.key,
    required this.index,
    required this.goal,
  });

  @override
  State<EditGoalPage> createState() => _EditGoalPageState();
}

class _EditGoalPageState extends State<EditGoalPage> {
  late TextEditingController title;
  late TextEditingController target;
  late TextEditingController saved;
  final GoalService service = GoalService();

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.goal.title);
    target =
        TextEditingController(text: widget.goal.targetAmount.toString());
    saved =
        TextEditingController(text: widget.goal.savedAmount.toString());
  }

  Future<void> update() async {
    final titleText = title.text.trim();
    final targetAmount = double.tryParse(target.text);
    final savedAmount = double.tryParse(saved.text);

    if (titleText.isEmpty ||
        targetAmount == null ||
        targetAmount <= 0 ||
        savedAmount == null ||
        savedAmount < 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid goal values.')),
      );
      return;
    }

    await service.updateGoal(
      widget.index,
      GoalModel(
        title: titleText,
        targetAmount: targetAmount,
        savedAmount: savedAmount,
        targetDate: widget.goal.targetDate,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    title.dispose();
    target.dispose();
    saved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FosScaffold(
      title: 'Edit goal',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: target,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Target'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: saved,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Saved'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(label: 'Update goal', onPressed: update),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
