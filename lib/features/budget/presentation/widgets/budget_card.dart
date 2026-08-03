import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/fos_ui.dart';

class BudgetCard extends StatelessWidget {
  final String title;
  final String remaining;

  const BudgetCard({super.key, required this.title, required this.remaining});

  @override
  Widget build(BuildContext context) {
    return FosMetricTile(
      label: title,
      value: remaining,
      icon: Icons.pie_chart_outline_rounded,
      color: AppColors.brass,
    );
  }
}
