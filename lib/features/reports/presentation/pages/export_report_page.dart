import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/export/report_export_service.dart';
import '../../../../services/finance_service.dart';

class ExportReportPage extends StatefulWidget {
  const ExportReportPage({super.key});

  @override
  State<ExportReportPage> createState() => _ExportReportPageState();
}

class _ExportReportPageState extends State<ExportReportPage> {
  final ReportExportService export = ReportExportService();
  final FinanceService finance = FinanceService();
  late DateTime _month;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  String get _label {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${names[_month.month - 1]} ${_month.year}';
  }

  Future<void> _run(Future<void> Function() action, String okMsg) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(okMsg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final income = finance.monthIncome(_month.year, _month.month);
    final expense = finance.monthExpense(_month.year, _month.month);
    final emis = finance.getEmisForMonth(_month.year, _month.month);

    return FosScaffold(
      title: 'Month statement',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const FosSectionHeader(
            title: 'Share statement',
            subtitle: 'PDF or Excel for the selected month',
          ),
          FosSurface(
            child: Row(
              children: [
                IconButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _month =
                                DateTime(_month.year, _month.month - 1);
                          }),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    _label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _month =
                                DateTime(_month.year, _month.month + 1);
                          }),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FosMetricTile(
            label: 'Month income',
            value: '₹${income.toStringAsFixed(2)}',
            icon: Icons.south_west_rounded,
            color: AppColors.mint,
          ),
          FosMetricTile(
            label: 'Month expense',
            value: '₹${expense.toStringAsFixed(2)}',
            icon: Icons.north_east_rounded,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'EMIs due',
            value: '${emis.length}',
            icon: Icons.calendar_month_outlined,
            color: AppColors.brass,
          ),
          const SizedBox(height: AppSpacing.md),
          FosSurface(
            child: Column(
              children: [
                FosPrimaryButton(
                  label: _busy ? 'Working…' : 'Share PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  onPressed: _busy
                      ? null
                      : () => _run(
                            () => export.exportPdf(
                              year: _month.year,
                              month: _month.month,
                            ),
                            'PDF ready to share',
                          ),
                ),
                const SizedBox(height: AppSpacing.md),
                FosSecondaryButton(
                  label: 'Share Excel',
                  icon: Icons.table_chart_outlined,
                  onPressed: _busy
                      ? null
                      : () => _run(
                            () => export.exportExcel(
                              year: _month.year,
                              month: _month.month,
                            ),
                            'Excel ready to share',
                          ),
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
                    'Built from local Hive data: month income/expense, EMI dues, and transactions.',
                    style: theme.textTheme.bodyMedium,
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
