import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/bank_account_box.dart';
import '../../../../database/models/bank_account_model.dart';
import '../../../../services/bank_account_service.dart';
import 'add_bank_account_page.dart';
import 'bank_transfer_page.dart';
import 'edit_bank_account_page.dart';
import 'transfer_history_page.dart';

class BankAccountPage extends StatelessWidget {
  BankAccountPage({super.key});

  final BankAccountService _service = BankAccountService();

  Future<void> deleteAccount(int index) async {
    await _service.deleteAccount(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Bank Accounts',
      actions: [
        IconButton(
          icon: const Icon(Icons.swap_horiz_rounded),
          tooltip: 'Transfer Money',
          onPressed: () async {
            await Navigator.push(
              context,
              fosRoute(const BankTransferPage()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.history_rounded),
          tooltip: 'Transfer History',
          onPressed: () async {
            await Navigator.push(
              context,
              fosRoute(TransferHistoryPage()),
            );
          },
        ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            fosRoute(const AddBankAccountPage()),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: ValueListenableBuilder(
        valueListenable: BankAccountBox.box.listenable(),
        builder: (context, box, _) {
          final List<BankAccountModel> accounts = box.values.toList();

          if (accounts.isEmpty) {
            return Center(
              child: Text(
                'No bank accounts added',
                style: theme.textTheme.titleMedium,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              final initial = account.bankName.trim().isEmpty
                  ? '?'
                  : account.bankName.trim().substring(0, 1).toUpperCase();

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                onTap: () async {
                  await Navigator.push(
                    context,
                    fosRoute(
                      EditBankAccountPage(
                        index: index,
                        account: account,
                      ),
                    ),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.brass.withValues(alpha: 0.18),
                      foregroundColor: AppColors.brassDeep,
                      child: Text(initial),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.bankName,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            account.accountType,
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            'A/C : ${account.accountNumber}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${account.balance.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall,
                          ),
                          if (account.isPrimary) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Primary',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.brass,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async => deleteAccount(index),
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
