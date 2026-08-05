import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/loan_box.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/finance_service.dart';
import '../../../loans/presentation/pages/loan_details_page.dart';
import '../../../loans/presentation/pages/loan_page.dart';

class EmiCalendarPage extends StatefulWidget {
  const EmiCalendarPage({super.key});

  @override
  State<EmiCalendarPage> createState() => _EmiCalendarPageState();
}

class _EmiCalendarPageState extends State<EmiCalendarPage> {
  final _finance = FinanceService();
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _shift(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  String get _monthLabel {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byDay = _finance.getEmiCalendarDays(_month.year, _month.month);
    final dues = _finance.getEmisForMonth(_month.year, _month.month);
    final monthTotal =
        dues.fold<double>(0, (sum, l) => sum + l.emi);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday =
        DateTime(_month.year, _month.month, 1).weekday % 7; // Sun=0
    final today = DateTime.now();

    return FosScaffold(
      title: 'EMI calendar',
      tone: FosTone.emi,
      actions: [
        IconButton(
          tooltip: 'All loans',
          icon: const Icon(Icons.list_alt_rounded),
          onPressed: () {
            Navigator.push(context, fosRoute(LoanPage()));
          },
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          FosSurface(
            emphasized: true,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_left_rounded,
                      color: Colors.white),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _monthLabel,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dues.isEmpty
                            ? 'No EMIs due this month'
                            : '${dues.length} due · ₹${monthTotal.toStringAsFixed(0)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _shift(1),
                  icon: const Icon(Icons.chevron_right_rounded,
                      color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosSurface(
            child: Column(
              children: [
                Row(
                  children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                      .map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: firstWeekday + daysInMonth,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                  ),
                  itemBuilder: (context, index) {
                    if (index < firstWeekday) {
                      return const SizedBox.shrink();
                    }
                    final day = index - firstWeekday + 1;
                    final loans = byDay[day] ?? const <LoanModel>[];
                    final hasDue = loans.isNotEmpty;
                    final isToday = today.year == _month.year &&
                        today.month == _month.month &&
                        today.day == day;

                    return Material(
                      color: hasDue
                          ? AppColors.brass.withValues(alpha: 0.22)
                          : (isToday
                              ? AppColors.mistDeep
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: hasDue
                            ? () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  showDragHandle: true,
                                  builder: (ctx) {
                                    return Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          16, 0, 16, 24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Due ${_month.day == day ? '' : ''}$day/${_month.month}/${_month.year}',
                                            style:
                                                theme.textTheme.titleLarge,
                                          ),
                                          const SizedBox(height: 12),
                                          ...loans.map(
                                            (loan) => ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(loan.loanName),
                                              subtitle:
                                                  Text(loan.lenderName),
                                              trailing: Text(
                                                '₹${loan.emi.toStringAsFixed(0)}',
                                                style: theme
                                                    .textTheme.titleMedium,
                                              ),
                                              onTap: () {
                                                Navigator.pop(ctx);
                                                final values =
                                                    LoanBox.box.values.toList();
                                                final boxIndex =
                                                    values.indexWhere(
                                                  (l) =>
                                                      identical(l, loan) ||
                                                      (l.loanName ==
                                                              loan.loanName &&
                                                          l.lenderName ==
                                                              loan.lenderName &&
                                                          l.nextEmiDate ==
                                                              loan
                                                                  .nextEmiDate),
                                                );
                                                if (boxIndex < 0) return;
                                                Navigator.push(
                                                  context,
                                                  fosRoute(
                                                    LoanDetailsPage(
                                                      index: boxIndex,
                                                      loan: values[boxIndex],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              }
                            : null,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$day',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: isToday || hasDue
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: hasDue
                                    ? AppColors.brassDeep
                                    : null,
                              ),
                            ),
                            if (hasDue)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: const BoxDecoration(
                                  color: AppColors.brass,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const FosSectionHeader(
            title: 'This month’s dues',
            subtitle: 'Tap a day with a brass dot for details',
          ),
          if (dues.isEmpty)
            const FosEmptyState(
              icon: Icons.event_available_rounded,
              title: 'Clear month',
              subtitle: 'No active EMI due dates fall in this month.',
              color: AppColors.mint,
            )
          else
            ...dues.map(
              (loan) => FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    const FosIconBadge(
                      icon: Icons.calendar_month_outlined,
                      color: AppColors.brass,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(loan.loanName,
                              style: theme.textTheme.titleMedium),
                          Text(
                            '${loan.lenderName} · '
                            '${loan.nextEmiDate.day}/${loan.nextEmiDate.month}/${loan.nextEmiDate.year}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${loan.emi.toStringAsFixed(0)}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
