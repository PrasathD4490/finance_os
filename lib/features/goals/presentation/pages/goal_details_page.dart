import 'package:flutter/material.dart';

import '../../../../database/models/goal_model.dart';

class GoalDetailsPage extends StatelessWidget {
  final GoalModel goal;

  const GoalDetailsPage({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Goal Details"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text("Goal"),
            trailing: Text(goal.title),
          ),
          ListTile(
            title: const Text("Target"),
            trailing: Text(
              "₹${goal.targetAmount}",
            ),
          ),
          ListTile(
            title: const Text("Saved"),
            trailing: Text(
              "₹${goal.savedAmount}",
            ),
          ),
          ListTile(
            title: const Text("Progress"),
            trailing: Text(
              "${(goal.progress * 100).toStringAsFixed(1)}%",
            ),
          ),
        ],
      ),
    );
  }
}