import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/finance_service.dart';
import '../../../../services/home_widget_service.dart';
import '../../../../services/loan_service.dart';
import '../../../../services/notification/notification_service.dart';
import '../../../bank/presentation/pages/pay_emi_from_bank_page.dart';
import 'loan_history_page.dart';

class LoanDetailsPage extends StatefulWidget {
  final int index;
  final LoanModel loan;

  const LoanDetailsPage({
    super.key,
    required this.index,
    required this.loan,
  });

  @override
  State<LoanDetailsPage> createState() => _LoanDetailsPageState();
}

class _LoanDetailsPageState extends State<LoanDetailsPage> {
  late LoanModel loan;
  final _amountController = TextEditingController();
  final _loanService = LoanService();
  bool _paying = false;

  @override
  void initState() {
    super.initState();
    loan = widget.loan;
    _amountController.text = loan.emi.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pay({required bool fullEmi}) async {
    final amount = fullEmi
        ? loan.emi
        : (double.tryParse(_amountController.text) ?? 0);

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid payment amount.')),
      );
      return;
    }

    final preview = _loanService.previewPayment(loan: loan, amount: amount);
    final needsConfirm = !fullEmi || (amount - loan.emi).abs() > 0.009;

    if (needsConfirm) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirm payment'),
          content: Text(
            'Pay ₹${preview['applied']!.toStringAsFixed(2)}?\n\n'
            'Monthly EMI stays ₹${loan.emi.toStringAsFixed(2)}.\n'
            'Outstanding → ₹${preview['outstanding']!.toStringAsFixed(2)}\n'
            'Remaining months → ${preview['remainingMonths']!.toInt()}'
            '${preview['outstanding']! <= 0 ? '\n\nThis will close the loan.' : ''}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm & pay'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }

    setState(() => _paying = true);
    try {
      final updated = await _loanService.applyPayment(
        index: widget.index,
        loan: loan,
        amount: amount,
      );
      if (!mounted) return;
      setState(() {
        loan = updated;
        _amountController.text = updated.emi.toStringAsFixed(2);
      });
      // ignore: unawaited_futures
      HomeWidgetService.instance.update();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Paid ₹${amount.toStringAsFixed(2)} on ${loan.loanName}. '
            '${updated.status == 'Closed' ? 'Loan closed.' : 'Remaining ${updated.remainingMonths} months.'}',
          ),
        ),
      );
      if (updated.status == 'Closed') {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paid = loan.tenureMonths - loan.remainingMonths;
    final progress =
        loan.tenureMonths == 0 ? 0.0 : paid / loan.tenureMonths;
    final isActive = loan.status == 'Active';
    final finance = FinanceService();
    final dueLabel = finance.emiDueLabel(loan);
    final ticker = finance.emiTickerLine(loan);
    final next =
        '${loan.nextEmiDate.day}/${loan.nextEmiDate.month}/${loan.nextEmiDate.year}';

    return FosScaffold(
      title: 'Loan details',
      tone: FosTone.loans,
      actions: [
        IconButton(
          tooltip: 'All payment history',
          icon: const Icon(Icons.history_rounded),
          onPressed: () {
            Navigator.push(context, fosRoute(LoanHistoryPage()));
          },
        ),
      ],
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
                const SizedBox(height: 12),
                Text(
                  ticker,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.brass,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'EMI countdown',
            value: dueLabel,
            icon: Icons.timer_outlined,
            color: finance.daysUntilEmi(loan) < 0
                ? AppColors.coral
                : AppColors.brass,
          ),
          FosMetricTile(
            label: 'Next EMI date',
            value: next,
            icon: Icons.event_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Outstanding',
            value: '₹${loan.outstandingAmount.toStringAsFixed(2)}',
            icon: Icons.money_outlined,
            color: AppColors.coral,
          ),
          FosMetricTile(
            label: 'Monthly EMI',
            value: '₹${loan.emi.toStringAsFixed(2)}',
            icon: Icons.calendar_month_outlined,
            color: AppColors.brass,
          ),
          const SizedBox(height: AppSpacing.md),
          if (isActive) ...[
            const FosSectionHeader(
              title: 'Make a payment',
              subtitle: 'Full EMI, partial, or extra amount anytime',
            ),
            FosSurface(
              child: Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    enabled: !_paying,
                    decoration: const InputDecoration(
                      labelText: 'Payment amount',
                      prefixIcon: Icon(Icons.currency_rupee_rounded),
                      helperText: 'Less than EMI = partial · More = EMI + extra',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FosPrimaryButton(
                    label: _paying ? 'Processing…' : 'Pay custom amount',
                    icon: Icons.payments_outlined,
                    onPressed: _paying ? null : () => _pay(fullEmi: false),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FosSecondaryButton(
                    label: 'Pay full EMI (₹${loan.emi.toStringAsFixed(0)})',
                    icon: Icons.done_all_rounded,
                    onPressed: _paying ? null : () => _pay(fullEmi: true),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FosSecondaryButton(
                    label: 'Pay from bank account',
                    icon: Icons.account_balance_outlined,
                    onPressed: _paying
                        ? null
                        : () async {
                            final ok = await Navigator.push<bool>(
                              context,
                              fosRoute(
                                PayEmiFromBankPage(
                                  initialLoanIndex: widget.index,
                                ),
                              ),
                            );
                            if (ok != true || !mounted) return;
                            final loans = _loanService.getLoans();
                            if (widget.index >= loans.length) return;
                            setState(() {
                              loan = loans[widget.index];
                              _amountController.text =
                                  loan.emi.toStringAsFixed(2);
                            });
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FosSecondaryButton(
              label: 'Send EMI reminder now',
              icon: Icons.notifications_active_outlined,
              onPressed: () async {
                final result =
                    await NotificationService.instance.showEmiReminder(
                  loanName: loan.loanName,
                  lenderName: loan.lenderName,
                  amount: loan.emi,
                  dueLabel: dueLabel,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result == NotifyResult.shown
                          ? 'Reminder shown for ${loan.loanName} — $dueLabel. Check notification shade.'
                          : (NotificationService.instance.lastMessage ??
                              'Could not send reminder.'),
                    ),
                    duration: const Duration(seconds: 5),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const FosSectionHeader(title: 'Loan info'),
          FosMetricTile(
            label: 'Status',
            value: loan.status,
            icon: Icons.info_outline_rounded,
            color: isActive ? AppColors.mint : AppColors.coral,
          ),
          FosMetricTile(
            label: 'Lender / company',
            value: loan.lenderName,
            icon: Icons.business_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Loan type',
            value: loan.loanType,
            icon: Icons.category_outlined,
            color: AppColors.brassDeep,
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
            label: 'Remaining months',
            value: '${loan.remainingMonths}',
            icon: Icons.hourglass_bottom_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Outstanding principal',
            value: '₹${loan.outstandingPrincipal.toStringAsFixed(2)}',
            icon: Icons.account_balance_outlined,
            color: AppColors.brassDeep,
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
                  '$paid / ${loan.tenureMonths} EMI cycles recorded',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const FosSectionHeader(title: 'This loan’s payment history'),
          if (loan.paymentHistory.isEmpty)
            FosSurface(
              child: Text(
                'No payments yet',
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
          const SizedBox(height: AppSpacing.sm),
          FosSecondaryButton(
            label: 'View all loans history',
            icon: Icons.history_rounded,
            onPressed: () {
              Navigator.push(context, fosRoute(LoanHistoryPage()));
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
