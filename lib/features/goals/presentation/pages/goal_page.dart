import 'package:flutter/material.dart';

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
    final goal = GoalModel(
      title: titleController.text,
      targetAmount: double.parse(targetController.text),
      savedAmount: 0,
      targetDate: targetDate,
    );

    await service.addGoal(goal);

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
    return Scaffold(
      appBar: AppBar(title: const Text("Add Goal")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Goal Title",
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Target Amount",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveGoal,
              child: const Text("Save Goal"),
            ),
          ],
        ),
      ),
    );
  }
}