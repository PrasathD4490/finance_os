import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/stock_history_service.dart';

class StockHistoryPage extends StatelessWidget {
  const StockHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = StockHistoryService.instance.allNewestFirst();

    return FosScaffold(
      title: 'Stock trade history',
      body: rows.isEmpty
          ? Center(
              child: Text(
                'No trades yet.\nBuy or sell stocks to build history.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: rows.length,
              itemBuilder: (context, index) {
                final row = rows[index];
                final isBuy = row['type'] == 'buy';
                final date = DateTime.tryParse('${row['date']}');
                final dateLabel = date == null
                    ? ''
                    : '${date.day}/${date.month}/${date.year}';
                final qty = row['quantity'];
                final price = (row['price'] as num?)?.toDouble() ?? 0;
                final pl = (row['profitLoss'] as num?)?.toDouble();

                return FosSurface(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FosIconBadge(
                        icon: isBuy
                            ? Icons.add_shopping_cart_rounded
                            : Icons.sell_outlined,
                        color: isBuy ? AppColors.mint : AppColors.coral,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${isBuy ? 'BUY' : 'SELL'} · ${row['company']}',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '${row['symbol']} · $dateLabel',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Qty $qty @ ₹${price.toStringAsFixed(2)}',
                              style: theme.textTheme.bodyMedium,
                            ),
                            if (pl != null)
                              Text(
                                'P/L ₹${pl.toStringAsFixed(2)}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: pl >= 0
                                      ? AppColors.mint
                                      : AppColors.coral,
                                ),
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
