import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/loan_service.dart';

class LoanHistoryPage extends StatelessWidget {
  LoanHistoryPage({super.key});

  final LoanService _service = LoanService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = _service.allPaymentHistory();

    return FosScaffold(
      title: 'Loan payment history',
      body: rows.isEmpty
          ? Center(
              child: Text(
                'No payments yet.\nPay EMI or a custom amount on a loan.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: rows.length,
              itemBuilder: (context, index) {
                final row = rows[index];
                return FosSurface(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FosIconBadge(
                        icon: Icons.history_rounded,
                        color: AppColors.mint,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              row['loan'] ?? '',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              row['lender'] ?? '',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              row['entry'] ?? '',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
