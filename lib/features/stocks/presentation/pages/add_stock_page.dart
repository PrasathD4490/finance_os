import 'package:flutter/material.dart';

import '../../../../database/models/stock_model.dart';
import '../../../../services/stock_service.dart';

class AddStockPage extends StatefulWidget {
  const AddStockPage({super.key});

  @override
  State<AddStockPage> createState() => _AddStockPageState();
}

class _AddStockPageState extends State<AddStockPage> {
  final companyController = TextEditingController();
  final symbolController = TextEditingController();
  final quantityController = TextEditingController();
  final buyPriceController = TextEditingController();
  final currentPriceController = TextEditingController();

  final StockService _stockService = StockService();

  Future<void> saveStock() async {
    final company = companyController.text.trim();
    final symbol = symbolController.text.trim();

    final quantity =
        int.tryParse(quantityController.text) ?? 0;

    final buyPrice =
        double.tryParse(buyPriceController.text) ?? 0;

    final currentPrice =
        double.tryParse(currentPriceController.text) ?? 0;

    if (company.isEmpty ||
        symbol.isEmpty ||
        quantity <= 0 ||
        buyPrice <= 0 ||
        currentPrice <= 0) {
      return;
    }

    final stock = StockModel(
      company: company,
      symbol: symbol,
      quantity: quantity,
      buyPrice: buyPrice,
      currentPrice: currentPrice,
    );

    await _stockService.addStock(stock);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget field(
    TextEditingController controller,
    String label,
    TextInputType type,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    companyController.dispose();
    symbolController.dispose();
    quantityController.dispose();
    buyPriceController.dispose();
    currentPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Stock"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            field(
              companyController,
              "Company Name",
              TextInputType.text,
            ),
            field(
              symbolController,
              "Stock Symbol",
              TextInputType.text,
            ),
            field(
              quantityController,
              "Quantity",
              TextInputType.number,
            ),
            field(
              buyPriceController,
              "Buy Price",
              TextInputType.number,
            ),
            field(
              currentPriceController,
              "Current Price",
              TextInputType.number,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveStock,
                child: const Text("Save Stock"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}