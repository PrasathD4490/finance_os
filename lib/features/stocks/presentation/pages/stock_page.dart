import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/stock_box.dart';
import '../../../../database/models/stock_model.dart';
import '../../../../services/stock_service.dart';
import 'add_stock_page.dart';
import 'edit_stock_page.dart';
import 'portfolio_page.dart';
import 'stock_details_page.dart';

class StockPage extends StatelessWidget {
  StockPage({super.key});

  final StockService _stockService = StockService();

  Future<void> deleteStock(int index) async {
    await _stockService.deleteStock(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Stocks',
      actions: [
        IconButton(
          icon: const Icon(Icons.pie_chart_outline_rounded),
          tooltip: 'Portfolio',
          onPressed: () => Navigator.push(context, fosRoute(PortfolioPage())),
        ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.push(context, fosRoute(const AddStockPage())),
        child: const Icon(Icons.add_rounded),
      ),
      body: ValueListenableBuilder(
        valueListenable: StockBox.box.listenable(),
        builder: (context, box, _) {
          final List<StockModel> stocks = box.values.toList();

          if (stocks.isEmpty) {
            return Center(
              child: Text('No stocks added', style: theme.textTheme.titleMedium),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: stocks.length,
            itemBuilder: (context, index) {
              final stock = stocks[index];
              final profit = stock.profitLoss >= 0;

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.push(
                    context,
                    fosRoute(StockDetailsPage(stock: stock)),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stock.company, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(stock.symbol, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 8),
                          Text('Qty ${stock.quantity}',
                              style: theme.textTheme.bodyMedium),
                          Text(
                            'Investment ₹${stock.investment.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            'P/L ₹${stock.profitLoss.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: profit ? AppColors.mint : AppColors.coral,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              fosRoute(
                                EditStockPage(index: index, stock: stock),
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
                                  title: const Text('Delete stock'),
                                  content: const Text(
                                    'Are you sure you want to delete this stock?',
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
                            if (confirm == true) await deleteStock(index);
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
