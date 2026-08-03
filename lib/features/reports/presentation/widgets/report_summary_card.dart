import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/fos_ui.dart';

class ReportSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const ReportSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FosMetricTile(
      label: title,
      value: value,
      icon: icon,
      color: color == Colors.green
          ? AppColors.mint
          : color == Colors.red
              ? AppColors.coral
              : color,
    );
  }
}
