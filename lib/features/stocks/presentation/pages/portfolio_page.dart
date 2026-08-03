import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/stock_box.dart';
import '../../../../services/portfolio_service.dart';

class PortfolioPage extends StatelessWidget {
  PortfolioPage({super.key});

  final PortfolioService portfolioService = PortfolioService();

  @override
  Widget build(BuildContext context) {
    return FosScaffold(
      title: 'Portfolio',
      body: ValueListenableBuilder(
        valueListenable: StockBox.box.listenable(),
        builder: (context, box, _) {
          final profit = portfolioService.getProfitLoss();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              FosMetricTile(
                label: 'Total stocks',
                value: portfolioService.getTotalStocks().toString(),
                icon: Icons.inventory_2_outlined,
                color: AppColors.inkSoft,
              ),
              FosMetricTile(
                label: 'Total investment',
                value:
                    '₹${portfolioService.getTotalInvestment().toStringAsFixed(2)}',
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.brass,
              ),
              FosMetricTile(
                label: 'Current value',
                value:
                    '₹${portfolioService.getCurrentValue().toStringAsFixed(2)}',
                icon: Icons.show_chart_rounded,
                color: AppColors.mint,
              ),
              FosMetricTile(
                label: 'Overall profit / loss',
                value: '₹${profit.toStringAsFixed(2)}',
                icon: profit >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: profit >= 0 ? AppColors.mint : AppColors.coral,
              ),
            ],
          );
        },
      ),
    );
  }
}
