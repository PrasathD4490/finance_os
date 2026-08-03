import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/loan_service.dart';

class LoanDetailsPage extends StatelessWidget {
  final int index;
  final LoanModel loan;

  const LoanDetailsPage({
    super.key,
    required this.index,
    required this.loan,
  });

  Future<void> payEmi(BuildContext context) async {
    if (loan.remainingMonths <= 0) return;

    final updatedLoan = LoanModel(
      loanName: loan.loanName,
      loanType: loan.loanType,
      lenderName: loan.lenderName,
      status: loan.remainingMonths == 1 ? 'Closed' : 'Active',
      principalAmount: loan.principalAmount,
      interestRate: loan.interestRate,
      tenureMonths: loan.tenureMonths,
      processingFee: loan.processingFee,
      gst: loan.gst,
      insurance: loan.insurance,
      documentationCharges: loan.documentationCharges,
      otherCharges: loan.otherCharges,
      chargesIncluded: loan.chargesIncluded,
      emi: loan.emi,
      totalCharges: loan.totalCharges,
      totalInterest: loan.totalInterest,
      totalRepayment: loan.totalRepayment,
      startDate: loan.startDate,
      emiDueDay: loan.emiDueDay,
      nextEmiDate: DateTime(
        loan.nextEmiDate.year,
        loan.nextEmiDate.month + 1,
        loan.nextEmiDate.day,
      ),
      lastEmiPaidDate: DateTime.now(),
      principalPaid: loan.principalPaid + loan.emi,
      interestPaid: loan.interestPaid,
      outstandingPrincipal: loan.outstandingPrincipal - loan.emi,
      outstandingAmount: loan.outstandingAmount - loan.emi,
      remainingMonths: loan.remainingMonths - 1,
      description: loan.description,
      paymentHistory: [
        ...loan.paymentHistory,
        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} - EMI ₹${loan.emi.toStringAsFixed(2)} Paid',
      ],
    );

    await LoanService().updateLoan(index, updatedLoan);
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paid = loan.tenureMonths - loan.remainingMonths;
    final progress =
        loan.tenureMonths == 0 ? 0.0 : paid / loan.tenureMonths;
    final isActive = loan.status == 'Active';

    return FosScaffold(
      title: 'Loan details',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            emphasized: true,
            child: Column(
              children: [
                const FosIconBadge(
                  icon: Icons.account_balance_rounded,
                  color: AppColors.brass,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  loan.loanName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  loan.lenderName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'Loan type',
            value: loan.loanType,
            icon: Icons.category_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Status',
            value: loan.status,
            icon: Icons.info_outline_rounded,
            color: isActive ? AppColors.mint : AppColors.coral,
          ),
          FosMetricTile(
            label: 'Principal',
            value: '₹${loan.principalAmount.toStringAsFixed(2)}',
            icon: Icons.payments_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Interest rate',
            value: '${loan.interestRate.toStringAsFixed(2)} %',
            icon: Icons.percent_rounded,
            color: AppColors.brassDeep,
          ),
          FosMetricTile(
            label: 'Tenure',
            value: '${loan.tenureMonths} months',
            icon: Icons.schedule_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Monthly EMI',
            value: '₹${loan.emi.toStringAsFixed(2)}',
            icon: Icons.calendar_month_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Total charges',
            value: '₹${loan.totalCharges.toStringAsFixed(2)}',
            icon: Icons.receipt_long_outlined,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'Total interest',
            value: '₹${loan.totalInterest.toStringAsFixed(2)}',
            icon: Icons.trending_up_rounded,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'Total repayment',
            value: '₹${loan.totalRepayment.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Outstanding principal',
            value: '₹${loan.outstandingPrincipal.toStringAsFixed(2)}',
            icon: Icons.account_balance_outlined,
            color: AppColors.brassDeep,
          ),
          FosMetricTile(
            label: 'Outstanding amount',
            value: '₹${loan.outstandingAmount.toStringAsFixed(2)}',
            icon: Icons.money_outlined,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'Remaining months',
            value: '${loan.remainingMonths}',
            icon: Icons.hourglass_bottom_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'EMI due day',
            value: '${loan.emiDueDay}',
            icon: Icons.event_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Description',
            value: loan.description.isEmpty ? '-' : loan.description,
            icon: Icons.notes_outlined,
            color: AppColors.brass,
          ),
          const SizedBox(height: AppSpacing.sm),
          FosSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Repayment progress', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.mistDeep,
                    color: AppColors.brass,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$paid / ${loan.tenureMonths} EMI paid',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const FosSectionHeader(title: 'Payment history'),
          if (loan.paymentHistory.isEmpty)
            FosSurface(
              child: Text(
                'No EMI payments yet',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            ...loan.paymentHistory.reversed.map(
              (payment) => FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    const FosIconBadge(
                      icon: Icons.payments_outlined,
                      color: AppColors.mint,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(payment, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          FosPrimaryButton(
            label: 'Pay EMI',
            icon: Icons.payment_outlined,
            onPressed: () {
              showDialog(
                context: context,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text('Pay EMI'),
                    content: Text(
                      'Pay EMI of ₹${loan.emi.toStringAsFixed(2)}?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(dialogContext);
                          await payEmi(context);
                        },
                        child: const Text('Pay'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
