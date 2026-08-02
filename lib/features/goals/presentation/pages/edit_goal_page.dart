import 'package:flutter/material.dart';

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
  State<EditGoalPage> createState() =>
      _EditGoalPageState();
}

class _EditGoalPageState
    extends State<EditGoalPage> {
  late TextEditingController title;
  late TextEditingController target;
  late TextEditingController saved;

  final GoalService service = GoalService();

  @override
  void initState() {
    super.initState();

    title = TextEditingController(
      text: widget.goal.title,
    );

    target = TextEditingController(
      text: widget.goal.targetAmount.toString(),
    );

    saved = TextEditingController(
      text: widget.goal.savedAmount.toString(),
    );
  }

  Future<void> update() async {
    await service.updateGoal(
      widget.index,
      GoalModel(
        title: title.text,
        targetAmount:
            double.parse(target.text),
        savedAmount:
            double.parse(saved.text),
        targetDate: widget.goal.targetDate,
      ),
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Goal"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: title),
            TextField(
              controller: target,
              keyboardType:
                  TextInputType.number,
            ),
            TextField(
              controller: saved,
              keyboardType:
                  TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: update,
              child:
                  const Text("Update Goal"),
            ),
          ],
        ),
      ),
    );
  }
}