import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/stock_model.dart';
import '../../../../services/stock_price_service.dart';
import '../../../../services/stock_service.dart';
import 'stock_history_page.dart';

class StockDetailsPage extends StatefulWidget {
  final int index;
  final StockModel stock;

  const StockDetailsPage({
    super.key,
    required this.index,
    required this.stock,
  });

  @override
  State<StockDetailsPage> createState() => _StockDetailsPageState();
}

class _StockDetailsPageState extends State<StockDetailsPage> {
  late StockModel stock;
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  final _service = StockService();
  bool _selling = false;

  @override
  void initState() {
    super.initState();
    stock = widget.stock;
    _qtyController.text = stock.quantity.toString();
    _priceController.text = stock.currentPrice.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _sell() async {
    final qty = int.tryParse(_qtyController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;

    setState(() => _selling = true);
    try {
      await _service.sellStock(
        index: widget.index,
        stock: stock,
        sellQty: qty,
        sellPrice: price,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sold $qty ${stock.symbol} @ ₹${price.toStringAsFixed(2)}. '
            'Saved in trade history.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _selling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pl = stock.profitLoss;
    final plColor = pl >= 0 ? AppColors.mint : AppColors.coral;
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Stock details',
      tone: FosTone.stocks,
      actions: [
        IconButton(
          tooltip: 'Trade history',
          icon: const Icon(Icons.history_rounded),
          onPressed: () {
            Navigator.push(context, fosRoute(const StockHistoryPage()));
          },
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            emphasized: true,
            child: Column(
              children: [
                const FosIconBadge(
                  icon: Icons.show_chart_rounded,
                  color: AppColors.brass,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  stock.company,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  stock.symbol,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FosMetricTile(
            label: 'Quantity',
            value: stock.quantity.toString(),
            icon: Icons.layers_outlined,
            color: AppColors.brass,
          ),
          FosMetricTile(
            label: 'Buy price',
            value: '₹${stock.buyPrice.toStringAsFixed(2)}',
            icon: Icons.shopping_cart_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Current price',
            value: '₹${stock.currentPrice.toStringAsFixed(2)}',
            icon: Icons.trending_up_rounded,
            color: AppColors.brassDeep,
          ),
          FosMetricTile(
            label: 'Investment',
            value: '₹${stock.investment.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet_outlined,
            color: AppColors.inkSoft,
          ),
          FosMetricTile(
            label: 'Current value',
            value: '₹${stock.currentValue.toStringAsFixed(2)}',
            icon: Icons.pie_chart_outline_rounded,
            color: AppColors.mint,
          ),
          FosMetricTile(
            label: 'Profit / loss',
            value: '₹${pl.toStringAsFixed(2)}',
            icon: Icons.insights_outlined,
            color: plColor,
          ),
          const SizedBox(height: AppSpacing.md),
          FosSecondaryButton(
            label: 'Refresh live price',
            icon: Icons.sync_rounded,
            onPressed: () async {
              final price =
                  await StockPriceService.instance.fetchPrice(stock.symbol);
              if (!mounted) return;
              if (price == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Could not fetch price. Try symbol like RELIANCE.NS',
                    ),
                  ),
                );
                return;
              }
              await _service.updateStock(
                widget.index,
                StockModel(
                  company: stock.company,
                  symbol: stock.symbol,
                  quantity: stock.quantity,
                  buyPrice: stock.buyPrice,
                  currentPrice: price,
                ),
              );
              setState(() {
                stock = StockModel(
                  company: stock.company,
                  symbol: stock.symbol,
                  quantity: stock.quantity,
                  buyPrice: stock.buyPrice,
                  currentPrice: price,
                );
                _priceController.text = price.toStringAsFixed(2);
              });
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Updated ${stock.symbol} to ₹${price.toStringAsFixed(2)}',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          const FosSectionHeader(
            title: 'Sell shares',
            subtitle: 'Logs to stock trade history',
          ),
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Quantity to sell (max ${stock.quantity})',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Sell price per share',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: _selling ? 'Selling…' : 'Sell now',
                  icon: Icons.sell_outlined,
                  onPressed: _selling ? null : _sell,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FosSecondaryButton(
            label: 'View trade history',
            icon: Icons.history_rounded,
            onPressed: () {
              Navigator.push(context, fosRoute(const StockHistoryPage()));
            },
          ),
        ],
      ),
    );
  }
}
