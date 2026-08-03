import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/models/stock_model.dart';

class StockDetailsPage extends StatelessWidget {
  final StockModel stock;

  const StockDetailsPage({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    final pl = stock.profitLoss;
    final plColor = pl >= 0 ? AppColors.mint : AppColors.coral;

    return FosScaffold(
      title: 'Stock details',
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
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  stock.symbol,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
        ],
      ),
    );
  }
}
