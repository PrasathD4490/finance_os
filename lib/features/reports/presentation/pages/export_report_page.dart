import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/export/report_export_service.dart';

class ExportReportPage extends StatelessWidget {
  ExportReportPage({super.key});

  final ReportExportService export = ReportExportService();

  @override
  Widget build(BuildContext context) {
    return FosScaffold(
      title: 'Export reports',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const FosSectionHeader(
            title: 'Download',
            subtitle: 'Export your finance data as PDF or Excel.',
          ),
          FosSurface(
            child: Column(
              children: [
                FosPrimaryButton(
                  label: 'Export PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  onPressed: () async => export.exportPdf(),
                ),
                const SizedBox(height: AppSpacing.md),
                FosSecondaryButton(
                  label: 'Export Excel',
                  icon: Icons.table_chart_outlined,
                  onPressed: () async => export.exportExcel(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosSurface(
            child: Row(
              children: [
                const FosIconBadge(
                  icon: Icons.info_outline_rounded,
                  color: AppColors.brass,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Files are generated on this device from your local data.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
