import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/stock_box.dart';
import '../../../../services/portfolio_service.dart';

class PortfolioPage extends StatelessWidget {
  PortfolioPage({super.key});

  final PortfolioService portfolioService = PortfolioService();

  Widget infoCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Portfolio")),
      body: ValueListenableBuilder(
        valueListenable: StockBox.box.listenable(),
        builder: (context, box, _) {
          final profit = portfolioService.getProfitLoss();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              infoCard(
                "Total Stocks",
                portfolioService.getTotalStocks().toString(),
                Icons.inventory,
                Colors.blue,
              ),

              infoCard(
                "Total Investment",
                "₹${portfolioService.getTotalInvestment().toStringAsFixed(2)}",
                Icons.account_balance_wallet,
                Colors.orange,
              ),

              infoCard(
                "Current Value",
                "₹${portfolioService.getCurrentValue().toStringAsFixed(2)}",
                Icons.show_chart,
                Colors.green,
              ),

              infoCard(
                "Overall Profit / Loss",
                "₹${profit.toStringAsFixed(2)}",
                profit >= 0 ? Icons.trending_up : Icons.trending_down,
                profit >= 0 ? Colors.green : Colors.red,
              ),
            ],
          );
        },
      ),
    );
  }
}
