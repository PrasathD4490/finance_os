import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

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

  Future<void> openAddStockPage(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddStockPage(),
      ),
    );
  }

  Future<void> openPortfolio(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PortfolioPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Portfolio"),
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () => openPortfolio(context),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: StockBox.box.listenable(),
        builder: (context, box, _) {
          final List<StockModel> stocks = box.values.toList();

          if (stocks.isEmpty) {
            return const Center(
              child: Text(
                "No Stocks Added",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            itemCount: stocks.length,
            itemBuilder: (context, index) {
              final stock = stocks[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StockDetailsPage(
                          stock: stock,
                        ),
                      ),
                    );
                  },
                  onLongPress: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditStockPage(
                          index: index,
                          stock: stock,
                        ),
                      ),
                    );
                  },
                  title: Text(
                    stock.company,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    "${stock.symbol}\n"
                    "Qty : ${stock.quantity}\n"
                    "Investment : ₹${stock.investment.toStringAsFixed(2)}",
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "₹${stock.profitLoss.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: stock.profitLoss >= 0
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => deleteStock(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openAddStockPage(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}