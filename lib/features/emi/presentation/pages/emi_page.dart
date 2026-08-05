import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/loan_box.dart';
import '../../../../services/finance_service.dart';
import '../../../loans/presentation/pages/loan_details_page.dart';
import 'emi_calendar_page.dart';

class EMIPage extends StatefulWidget {
  const EMIPage({super.key});

  @override
  State<EMIPage> createState() => _EMIPageState();
}

class _EMIPageState extends State<EMIPage> {
  final amountController = TextEditingController();
  final interestController = TextEditingController();
  final tenureController = TextEditingController();
  final finance = FinanceService();

  double emi = 0;
  double totalInterest = 0;
  double totalPayment = 0;

  void calculateEMI() {
    final principal = double.tryParse(amountController.text) ?? 0;
    final annualRate = double.tryParse(interestController.text) ?? 0;
    final months = int.tryParse(tenureController.text) ?? 0;

    if (principal <= 0 || annualRate <= 0 || months <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid loan amount, rate, and tenure.'),
        ),
      );
      return;
    }

    final monthlyRate = annualRate / 12 / 100;
    emi = principal *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);
    totalPayment = emi * months;
    totalInterest = totalPayment - principal;
    setState(() {});
  }

  @override
  void dispose() {
    amountController.dispose();
    interestController.dispose();
    tenureController.dispose();
    super.dispose();
  }

  int _indexOfLoan(loan) {
    final values = LoanBox.box.values.toList();
    return values.indexOf(loan);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'EMI',
      tone: FosTone.emi,
      actions: [
        IconButton(
          tooltip: 'EMI calendar',
          icon: const Icon(Icons.calendar_month_outlined),
          onPressed: () {
            Navigator.push(context, fosRoute(const EmiCalendarPage()));
          },
        ),
      ],
      body: ValueListenableBuilder(
        valueListenable: LoanBox.box.listenable(),
        builder: (context, box, _) {
          final upcoming = finance.getUpcomingEmis();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              const FosSectionHeader(
                title: 'Your EMI dues',
                subtitle: 'Tap a loan to open details',
              ),
              if (upcoming.isEmpty)
                FosSurface(
                  child: Text(
                    'No active loans with EMI dues yet.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                ...upcoming.map((loan) {
                  final days = finance.daysUntilEmi(loan);
                  final accent =
                      days < 0 ? AppColors.coral : AppColors.brass;
                  final index = _indexOfLoan(loan);
                  return FosSurface(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    onTap: index < 0
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              fosRoute(
                                LoanDetailsPage(index: index, loan: loan),
                              ),
                            );
                          },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            FosIconBadge(
                              icon: Icons.payments_outlined,
                              color: accent,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loan.loanName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    loan.lenderName,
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
                        const SizedBox(height: 10),
                        Text(
                          finance.emiTickerLine(loan),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          finance.emiDueLabel(loan),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(
                title: 'Quick calculator',
                subtitle: 'Simple estimate only — not a separate module',
              ),
              FosSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Loan amount',
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: interestController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Interest rate (%)',
                        prefixIcon: Icon(Icons.percent_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: tenureController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tenure (months)',
                        prefixIcon: Icon(Icons.schedule_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FosPrimaryButton(
                      label: 'Calculate EMI',
                      icon: Icons.calculate_outlined,
                      onPressed: calculateEMI,
                    ),
                  ],
                ),
              ),
              if (emi > 0) ...[
                const SizedBox(height: AppSpacing.md),
                FosMetricTile(
                  label: 'Monthly EMI',
                  value: '₹${emi.toStringAsFixed(2)}',
                  icon: Icons.payments_rounded,
                  color: AppColors.inkSoft,
                ),
                FosMetricTile(
                  label: 'Total interest',
                  value: '₹${totalInterest.toStringAsFixed(2)}',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.brass,
                ),
                FosMetricTile(
                  label: 'Total payment',
                  value: '₹${totalPayment.toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet_rounded,
                  color: AppColors.mint,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
