import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/fos_ui.dart';

class GoalCard extends StatelessWidget {
  final String title;
  final String progress;

  const GoalCard({
    super.key,
    required this.title,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return FosMetricTile(
      label: title,
      value: progress,
      icon: Icons.flag_outlined,
      color: AppColors.brass,
    );
  }
}
