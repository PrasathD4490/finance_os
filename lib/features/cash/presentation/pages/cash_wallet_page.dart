import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/cash_wallet_box.dart';
import '../../../../services/cash_wallet_service.dart';

class CashWalletPage extends StatelessWidget {
  CashWalletPage({super.key});

  final CashWalletService service = CashWalletService();

  Future<void> _changeBalance(
    BuildContext context,
    bool isDeposit,
  ) async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isDeposit ? 'Add cash' : 'Withdraw cash'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(controller.text);

                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid amount.')),
                  );
                  return;
                }

                double balance = service.getBalance();

                if (isDeposit) {
                  balance += amount;
                } else {
                  if (amount > balance) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Insufficient cash balance.'),
                      ),
                    );
                    return;
                  }
                  balance -= amount;
                }

                await service.updateBalance(balance);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Cash Wallet',
      tone: FosTone.cash,
      body: !Hive.isBoxOpen('cash_wallet')
          ? const Center(
              child: Text('Cash wallet is not ready. Restart the app.'),
            )
          : ValueListenableBuilder(
              valueListenable: CashWalletBox.box.listenable(),
              builder: (_, _, _) {
                final balance = service.getBalance();
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    FosSurface(
                      emphasized: true,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 36,
                            color: Colors.white70,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Available cash',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${balance.toStringAsFixed(2)}',
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: FosPrimaryButton(
                            label: 'Add',
                            icon: Icons.add_rounded,
                            expanded: false,
                            onPressed: () => _changeBalance(context, true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FosSecondaryButton(
                            label: 'Withdraw',
                            icon: Icons.remove_rounded,
                            expanded: false,
                            onPressed: () => _changeBalance(context, false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FosSurface(
                      child: Text(
                        'Cash updates stay local on this device and sync with transfers from bank accounts.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
