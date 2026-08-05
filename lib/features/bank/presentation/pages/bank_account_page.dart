import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/bank_account_box.dart';
import '../../../../database/models/bank_account_model.dart';
import '../../../../services/bank_account_service.dart';
import '../../../../services/finance_service.dart';
import '../../../../services/money_transfer_service.dart';
import 'add_bank_account_page.dart';
import 'bank_transfer_page.dart';
import 'edit_bank_account_page.dart';
import 'pay_emi_from_bank_page.dart';
import 'transfer_history_page.dart';

class BankAccountPage extends StatefulWidget {
  const BankAccountPage({super.key});

  @override
  State<BankAccountPage> createState() => _BankAccountPageState();
}

class _BankAccountPageState extends State<BankAccountPage> {
  final BankAccountService _service = BankAccountService();
  final MoneyTransferService _money = MoneyTransferService();
  final FinanceService _finance = FinanceService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _money.checkLowBalanceAlert(_finance.getMonthlyEMI());
    });
  }

  Future<void> deleteAccount(int index) async {
    final accounts = _service.getAccounts();
    if (index < 0 || index >= accounts.length) return;
    final name = accounts[index].bankName;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete bank account?'),
        content: Text(
          'Remove $name? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _service.deleteAccount(index);
  }

  Future<void> _addSalary() async {
    final accounts = _service.getAccounts();
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a bank account first.')),
      );
      return;
    }

    var bankIndex = _service.primaryIndex ?? 0;
    final amountController = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Salary credit'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: bankIndex,
                    decoration: const InputDecoration(labelText: 'Credit to'),
                    items: List.generate(accounts.length, (i) {
                      final a = accounts[i];
                      final tag = a.isPrimary ? ' · Primary' : '';
                      return DropdownMenuItem(
                        value: i,
                        child: Text('${a.bankName}$tag'),
                      );
                    }),
                    onChanged: (v) {
                      if (v != null) setLocal(() => bankIndex = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Salary amount',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Credit'),
                ),
              ],
            );
          },
        );
      },
    );

    final amount = double.tryParse(amountController.text) ?? 0;
    amountController.dispose();
    if (ok != true) return;

    try {
      await _money.creditSalary(bankIndex: bankIndex, amount: amount);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Credited ₹${amount.toStringAsFixed(2)} to '
            '${_service.getAccounts()[bankIndex].bankName}.',
          ),
        ),
      );
      await _money.checkLowBalanceAlert(_finance.getMonthlyEMI());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthlyEmi = _finance.getMonthlyEMI();

    return FosScaffold(
      title: 'Bank Accounts',
      tone: FosTone.cash,
      actions: [
        IconButton(
          icon: const Icon(Icons.swap_horiz_rounded),
          tooltip: 'Bank ↔ Cash',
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
          final total = _service.getTotalBalance();
          final low = _service.isLowForEmi(monthlyEmi);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              FosSurface(
                emphasized: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bank total',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '₹${total.toStringAsFixed(2)}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Monthly EMI due  ₹${monthlyEmi.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    if (low) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Low balance vs EMI — fund your primary account.',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.brass,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(
                title: 'Money actions',
                subtitle: 'Salary in · cash out · EMI from bank',
              ),
              Row(
                children: [
                  Expanded(
                    child: FosSecondaryButton(
                      label: 'Salary',
                      icon: Icons.south_west_rounded,
                      onPressed: _addSalary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FosSecondaryButton(
                      label: '↔ Cash',
                      icon: Icons.payments_outlined,
                      onPressed: () {
                        Navigator.push(
                          context,
                          fosRoute(const BankTransferPage()),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              FosPrimaryButton(
                label: 'Pay EMI from bank',
                icon: Icons.payment_outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    fosRoute(const PayEmiFromBankPage()),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(title: 'Accounts'),
              if (accounts.isEmpty)
                FosEmptyState(
                  icon: Icons.account_balance_rounded,
                  title: 'No bank accounts',
                  subtitle: 'Add your salary account to run EMIs and cash.',
                  color: AppColors.brass,
                  actionLabel: 'Add account',
                  onAction: () {
                    Navigator.push(
                      context,
                      fosRoute(const AddBankAccountPage()),
                    );
                  },
                )
              else
                ...List.generate(accounts.length, (index) {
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
                          backgroundColor:
                              AppColors.brass.withValues(alpha: 0.18),
                          foregroundColor: AppColors.brassDeep,
                          child: Text(initial),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      account.bankName,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  if (account.isPrimary)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.brass
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'PRIMARY',
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: AppColors.brassDeep,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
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
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            if (!account.isPrimary)
                              IconButton(
                                tooltip: 'Set as primary',
                                icon: const Icon(Icons.star_outline_rounded),
                                onPressed: () async {
                                  final name = account.bankName;
                                  await _service.setPrimary(index);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(this.context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '$name is now primary.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async => deleteAccount(index),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
