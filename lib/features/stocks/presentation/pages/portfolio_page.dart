import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/stock_box.dart';
import '../../../../services/khata_service.dart';
import '../../../../services/portfolio_service.dart';
import '../../../khata/presentation/pages/khata_page.dart';

class PortfolioPage extends StatelessWidget {
  PortfolioPage({super.key});

  final PortfolioService portfolioService = PortfolioService();

  @override
  Widget build(BuildContext context) {
    final khata = KhataService.instance;

    return FosScaffold(
      title: 'Portfolio',
      body: AnimatedBuilder(
        animation: Listenable.merge([
          StockBox.box.listenable(),
          khata.listenable(),
        ]),
        builder: (context, _) {
          final profit = portfolioService.getProfitLoss();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const FosSectionHeader(title: 'Stocks'),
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
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(
                title: 'Khata book',
                subtitle: 'Friend balances in your portfolio view',
              ),
              FosMetricTile(
                label: 'To receive',
                value: '₹${khata.totalReceivable.toStringAsFixed(2)}',
                icon: Icons.call_received_rounded,
                color: AppColors.mint,
                onTap: () =>
                    Navigator.push(context, fosRoute(const KhataPage())),
              ),
              FosMetricTile(
                label: 'To pay',
                value: '₹${khata.totalPayable.toStringAsFixed(2)}',
                icon: Icons.call_made_rounded,
                color: AppColors.coral,
                onTap: () =>
                    Navigator.push(context, fosRoute(const KhataPage())),
              ),
              FosMetricTile(
                label: 'Khata net',
                value: '₹${khata.netKhata.toStringAsFixed(2)}',
                icon: Icons.menu_book_rounded,
                color: AppColors.brass,
                onTap: () =>
                    Navigator.push(context, fosRoute(const KhataPage())),
              ),
            ],
          );
        },
      ),
    );
  }
}
