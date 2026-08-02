import 'package:flutter/material.dart';

import '../../../../database/models/stock_model.dart';
import '../../../../services/stock_service.dart';

class EditStockPage extends StatefulWidget {
  final int index;
  final StockModel stock;

  const EditStockPage({
    super.key,
    required this.index,
    required this.stock,
  });

  @override
  State<EditStockPage> createState() => _EditStockPageState();
}

class _EditStockPageState extends State<EditStockPage> {
  late final TextEditingController companyController;
  late final TextEditingController symbolController;
  late final TextEditingController quantityController;
  late final TextEditingController buyPriceController;
  late final TextEditingController currentPriceController;

  final StockService _stockService = StockService();

  @override
  void initState() {
    super.initState();

    companyController =
        TextEditingController(text: widget.stock.company);

    symbolController =
        TextEditingController(text: widget.stock.symbol);

    quantityController =
        TextEditingController(
      text: widget.stock.quantity.toString(),
    );

    buyPriceController =
        TextEditingController(
      text: widget.stock.buyPrice.toString(),
    );

    currentPriceController =
        TextEditingController(
      text: widget.stock.currentPrice.toString(),
    );
  }

  Future<void> updateStock() async {
    final updated = StockModel(
      company: companyController.text,
      symbol: symbolController.text,
      quantity: int.parse(quantityController.text),
      buyPrice: double.parse(buyPriceController.text),
      currentPrice: double.parse(currentPriceController.text),
    );

    await _stockService.updateStock(
      widget.index,
      updated,
    );

    if (mounted) {
      Navigator.pop(context);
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
        title: const Text("Edit Stock"),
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
                onPressed: updateStock,
                child: const Text("Update Stock"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}