import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/stock_box.dart';
import '../../../../database/models/stock_model.dart';
import '../../../../services/stock_price_service.dart';
import '../../../../services/stock_service.dart';
import 'add_stock_page.dart';
import 'edit_stock_page.dart';
import 'portfolio_page.dart';
import 'stock_details_page.dart';
import 'stock_history_page.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final StockService _stockService = StockService();
  final StockPriceService _prices = StockPriceService.instance;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (StockBox.box.isEmpty) return;
      if (_prices.shouldAutoRefreshDaily) {
        _refreshPrices(silent: true);
      }
    });
  }

  Future<void> deleteStock(int index) async {
    await _stockService.deleteStock(index);
  }

  Future<void> _refreshPrices({bool silent = false}) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final result = await _prices.refreshAllPrices();
      if (!mounted) return;
      if (!silent || result.failed > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Price refresh failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _prices.lastRefreshAt;
    final lastLabel = last == null
        ? 'Never refreshed'
        : 'Last refresh ${last.day}/${last.month} ${last.hour.toString().padLeft(2, '0')}:${last.minute.toString().padLeft(2, '0')}';

    return FosScaffold(
      title: 'Stocks',
      tone: FosTone.stocks,
      actions: [
        IconButton(
          icon: _refreshing
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sync_rounded),
          tooltip: 'Refresh live prices',
          onPressed: _refreshing ? null : () => _refreshPrices(),
        ),
        IconButton(
          icon: const Icon(Icons.history_rounded),
          tooltip: 'Trade history',
          onPressed: () =>
              Navigator.push(context, fosRoute(const StockHistoryPage())),
        ),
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
            return FosEmptyState(
              icon: Icons.show_chart_rounded,
              title: 'No stocks yet',
              subtitle:
                  'Add holdings with symbols like RELIANCE.NS for live prices.',
              color: AppColors.mint,
              actionLabel: 'Add stock',
              onAction: () =>
                  Navigator.push(context, fosRoute(const AddStockPage())),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            itemCount: stocks.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return FosSurface(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      const FosIconBadge(
                        icon: Icons.cloud_sync_outlined,
                        color: AppColors.mint,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Live prices',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '$lastLabel · auto once per day when you open Stocks',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _refreshing ? null : () => _refreshPrices(),
                        child: Text(_refreshing ? '…' : 'Refresh'),
                      ),
                    ],
                  ),
                );
              }

              final stockIndex = index - 1;
              final stock = stocks[stockIndex];
              final profit = stock.profitLoss >= 0;

              return FosSurface(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.push(
                    context,
                    fosRoute(
                      StockDetailsPage(index: stockIndex, stock: stock),
                    ),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stock.company,
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(stock.symbol, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 8),
                          Text(
                            'Qty ${stock.quantity} · LTP ₹${stock.currentPrice.toStringAsFixed(2)}',
                            style: theme.textTheme.bodyMedium,
                          ),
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
                                EditStockPage(
                                  index: stockIndex,
                                  stock: stock,
                                ),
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
                                    'Delete without logging a sell? Prefer Sell from details for history.',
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
                            if (confirm == true) {
                              await deleteStock(stockIndex);
                            }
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
