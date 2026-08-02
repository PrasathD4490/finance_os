import 'package:flutter/material.dart';

import '../../../../database/models/stock_model.dart';

class StockDetailsPage extends StatelessWidget {
  final StockModel stock;

  const StockDetailsPage({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stock Details")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.show_chart, size: 70),
                  const SizedBox(height: 15),
                  Text(
                    stock.company,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    stock.symbol,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          detailTile("Quantity", stock.quantity.toString()),

          detailTile("Buy Price", "₹${stock.buyPrice.toStringAsFixed(2)}"),

          detailTile(
            "Current Price",
            "₹${stock.currentPrice.toStringAsFixed(2)}",
          ),

          detailTile("Investment", "₹${stock.investment.toStringAsFixed(2)}"),

          detailTile(
            "Current Value",
            "₹${stock.currentValue.toStringAsFixed(2)}",
          ),

          detailTile(
            "Profit / Loss",
            "₹${stock.profitLoss.toStringAsFixed(2)}",
          ),
        ],
      ),
    );
  }

  Widget detailTile(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
