import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/report_service.dart';
import '../../../emi/presentation/pages/emi_calendar_page.dart';
import '../widgets/income_expense_chart.dart';
import 'export_report_page.dart';

class ReportsPage extends StatelessWidget {
  ReportsPage({super.key});

  final ReportService reportService = ReportService();

  @override
  Widget build(BuildContext context) {
    final summary = reportService.summary();
    double n(String key) => (summary[key] as num?)?.toDouble() ?? 0;

    return FosScaffold(
      title: 'Reports',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosMetricTile(
            label: 'Net worth',
            value: '₹${n("netWorth").toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet_rounded,
            color: AppColors.mint,
          ),
          const SizedBox(height: AppSpacing.sm),
          FosSurface(
            child: IncomeExpenseChart(
              income: n('income'),
              expense: n('expense'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'Total income',
            value: '₹${n("income").toStringAsFixed(2)}',
            icon: Icons.south_west_rounded,
            color: AppColors.mint,
          ),
          FosMetricTile(
            label: 'Total expense',
            value: '₹${n("expense").toStringAsFixed(2)}',
            icon: Icons.north_east_rounded,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'Loan amount',
            value: '₹${n("loan").toStringAsFixed(2)}',
            icon: Icons.handshake_outlined,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'Investment',
            value: '₹${n("investment").toStringAsFixed(2)}',
            icon: Icons.show_chart_rounded,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Portfolio value',
            value: '₹${n("portfolio").toStringAsFixed(2)}',
            icon: Icons.trending_up_rounded,
            color: AppColors.brass,
          ),
          const SizedBox(height: AppSpacing.md),
          FosPrimaryButton(
            label: 'Export reports',
            icon: Icons.download_rounded,
            onPressed: () {
              Navigator.push(context, fosRoute(const ExportReportPage()));
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          FosSecondaryButton(
            label: 'EMI calendar',
            icon: Icons.calendar_month_outlined,
            onPressed: () {
              Navigator.push(
                context,
                fosRoute(const EmiCalendarPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
