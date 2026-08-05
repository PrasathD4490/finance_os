import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/loan_box.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/finance_service.dart';
import '../../../../services/loan_service.dart';
import '../../../../services/notification/notification_service.dart';
import 'add_loan_page.dart';
import 'edit_loan_page.dart';
import 'loan_details_page.dart';
import 'loan_history_page.dart';

class LoanPage extends StatelessWidget {
  LoanPage({super.key});

  final LoanService _loanService = LoanService();

  Future<void> deleteLoan(int index) async {
    await _loanService.deleteLoan(index);
  }

  Future<void> openAddLoanPage(BuildContext context) async {
    await Navigator.push(context, fosRoute(const AddLoanPage()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Loans',
      tone: FosTone.loans,
      actions: [
        IconButton(
          tooltip: 'Payment history',
          icon: const Icon(Icons.history_rounded),
          onPressed: () {
            Navigator.push(context, fosRoute(LoanHistoryPage()));
          },
        ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () => openAddLoanPage(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: ValueListenableBuilder(
        valueListenable: LoanBox.box.listenable(),
        builder: (context, box, _) {
          final List<LoanModel> loans = box.values.toList();

          if (loans.isEmpty) {
            return FosEmptyState(
              icon: Icons.account_balance_rounded,
              title: 'No loans yet',
              subtitle:
                  'Track EMI, custom payments, and due dates in one place.',
              color: AppColors.coral,
              actionLabel: 'Add loan',
              onAction: () => openAddLoanPage(context),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];
              final active = loan.status == 'Active';

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(14),
                onTap: () async {
                  await Navigator.push(
                    context,
                    fosRoute(LoanDetailsPage(index: index, loan: loan)),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(loan.loanName, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text('${loan.loanType} · ${loan.lenderName}',
                              style: theme.textTheme.bodySmall),
                          const SizedBox(height: 8),
                          Text(
                            'Outstanding ₹${loan.outstandingAmount.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            FinanceService().emiTickerLine(loan),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.coral,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '₹${loan.emi.toStringAsFixed(2)} · ${FinanceService().emiDueLabel(loan)}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (active ? AppColors.mint : AppColors.coral)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              loan.status,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: active ? AppColors.mint : AppColors.coral,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_active_outlined),
                          color: AppColors.brass,
                          tooltip: 'Send EMI reminder now',
                          onPressed: () async {
                            final finance = FinanceService();
                            final due = finance.emiDueLabel(loan);
                            final result =
                                await NotificationService.instance
                                    .showEmiReminder(
                              loanName: loan.loanName,
                              lenderName: loan.lenderName,
                              amount: loan.emi,
                              dueLabel: due,
                            );
                            if (!context.mounted) return;
                            final msg = result == NotifyResult.shown
                                ? 'Reminder shown now for ${loan.loanName} '
                                    '(${loan.lenderName}) — $due. '
                                    'Check the notification shade.'
                                : (NotificationService.instance.lastMessage ??
                                    'Could not send reminder.');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(msg),
                                duration: const Duration(seconds: 5),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text('Delete loan'),
                                  content: const Text(
                                    'Are you sure you want to delete this loan?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                );
                              },
                            );
                            if (confirm == true) await deleteLoan(index);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              fosRoute(
                                EditLoanPage(index: index, loan: loan),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
