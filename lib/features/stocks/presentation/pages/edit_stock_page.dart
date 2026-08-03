import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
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
    symbolController = TextEditingController(text: widget.stock.symbol);
    quantityController =
        TextEditingController(text: widget.stock.quantity.toString());
    buyPriceController =
        TextEditingController(text: widget.stock.buyPrice.toString());
    currentPriceController =
        TextEditingController(text: widget.stock.currentPrice.toString());
  }

  Future<void> updateStock() async {
    final company = companyController.text.trim();
    final symbol = symbolController.text.trim();
    final quantity = int.tryParse(quantityController.text);
    final buyPrice = double.tryParse(buyPriceController.text);
    final currentPrice = double.tryParse(currentPriceController.text);

    if (company.isEmpty ||
        symbol.isEmpty ||
        quantity == null ||
        quantity <= 0 ||
        buyPrice == null ||
        buyPrice <= 0 ||
        currentPrice == null ||
        currentPrice <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid stock details.')),
      );
      return;
    }

    await _stockService.updateStock(
      widget.index,
      StockModel(
        company: company,
        symbol: symbol,
        quantity: quantity,
        buyPrice: buyPrice,
        currentPrice: currentPrice,
      ),
    );

    if (mounted) Navigator.pop(context);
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
    return FosScaffold(
      title: 'Edit stock',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: companyController,
                  decoration:
                      const InputDecoration(labelText: 'Company name'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: symbolController,
                  decoration:
                      const InputDecoration(labelText: 'Stock symbol'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: buyPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Buy price'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: currentPriceController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Current price'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: 'Update stock',
                  onPressed: updateStock,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
