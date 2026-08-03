import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/transaction_box.dart';
import '../../../../database/models/transaction_model.dart';
import '../../../../services/transaction_service.dart';
import 'add_transaction_page.dart';
import 'edit_transaction_page.dart';
import 'transaction_details_page.dart';

class TransactionPage extends StatelessWidget {
  TransactionPage({super.key});

  final TransactionService _service = TransactionService();

  Future<void> deleteTransaction(int index) async {
    await _service.deleteTransaction(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Transactions',
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.push(context, fosRoute(const AddTransactionPage())),
        child: const Icon(Icons.add_rounded),
      ),
      body: ValueListenableBuilder(
        valueListenable: TransactionBox.box.listenable(),
        builder: (context, box, _) {
          final List<TransactionModel> transactions = box.values.toList();

          if (transactions.isEmpty) {
            return Center(
              child: Text(
                'No transactions yet',
                style: theme.textTheme.titleMedium,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              final color =
                  transaction.isIncome ? AppColors.mint : AppColors.coral;

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                onTap: () {
                  Navigator.push(
                    context,
                    fosRoute(
                      TransactionDetailsPage(transaction: transaction),
                    ),
                  );
                },
                child: Row(
                  children: [
                    FosIconBadge(
                      icon: transaction.isIncome
                          ? Icons.south_west_rounded
                          : Icons.north_east_rounded,
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.title,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            '${transaction.category} · ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${transaction.amount.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        Navigator.push(
                          context,
                          fosRoute(
                            EditTransactionPage(
                              index: index,
                              transaction: transaction,
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => deleteTransaction(index),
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
