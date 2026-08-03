import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/transaction_model.dart';

class TransactionDetailsPage extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionDetailsPage({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final accent = isIncome ? AppColors.mint : AppColors.coral;

    return FosScaffold(
      title: 'Transaction',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            emphasized: true,
            child: Column(
              children: [
                FosIconBadge(
                  icon: isIncome
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: AppColors.brass,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  transaction.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '₹${transaction.amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'Type',
            value: isIncome ? 'Income' : 'Expense',
            icon: Icons.swap_vert_rounded,
            color: accent,
          ),
          FosMetricTile(
            label: 'Category',
            value: transaction.category,
            icon: Icons.category_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Date',
            value:
                '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
            icon: Icons.calendar_today_outlined,
            color: AppColors.inkSoft,
          ),
        ],
      ),
    );
  }
}
