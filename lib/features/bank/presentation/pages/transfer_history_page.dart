import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/bank_transfer_box.dart';
import '../../../../services/bank_transfer_service.dart';

class TransferHistoryPage extends StatelessWidget {
  TransferHistoryPage({super.key});

  final BankTransferService service = BankTransferService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Transfer History',
      body: ValueListenableBuilder(
        valueListenable: BankTransferBox.box.listenable(),
        builder: (context, _, _) {
          final transfers = service.getTransfers();

          if (transfers.isEmpty) {
            return Center(
              child: Text(
                'No transfers yet',
                style: theme.textTheme.titleMedium,
              ),
            );
          }

          final items = transfers.reversed.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final transfer = items[index];

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    const FosIconBadge(
                      icon: Icons.swap_horiz_rounded,
                      color: AppColors.brass,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${transfer.from} → ${transfer.to}',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            transfer.date.toString(),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${transfer.amount.toStringAsFixed(2)}',
                      style: theme.textTheme.titleSmall,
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
