import 'package:flutter/material.dart';

class GoalCard extends StatelessWidget {
  final String title;
  final double progress;

  const GoalCard({
    super.key,
    required this.title,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
            ),
            const SizedBox(height: 8),
            Text(
              "${(progress * 100).toStringAsFixed(1)}%",
            ),
          ],
        ),
      ),
    );
  }
}