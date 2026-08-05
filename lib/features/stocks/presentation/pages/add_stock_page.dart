import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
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
  bool _saving = false;

  Future<void> saveStock() async {
    if (_saving) return;

    final company = companyController.text.trim();
    final symbol = symbolController.text.trim();
    final quantity = int.tryParse(quantityController.text) ?? 0;
    final buyPrice = double.tryParse(buyPriceController.text) ?? 0;
    final currentPrice = double.tryParse(currentPriceController.text) ?? 0;

    if (company.isEmpty ||
        symbol.isEmpty ||
        quantity <= 0 ||
        buyPrice <= 0 ||
        currentPrice <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid stock details.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await _stockService.addStock(
        StockModel(
          company: company,
          symbol: symbol,
          quantity: quantity,
          buyPrice: buyPrice,
          currentPrice: currentPrice,
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
      setState(() => _saving = false);
    }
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
      title: 'Add stock',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: companyController,
                  enabled: !_saving,
                  decoration:
                      const InputDecoration(labelText: 'Company name'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: symbolController,
                  enabled: !_saving,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Stock symbol',
                    hintText: 'RELIANCE.NS or TCS.NS',
                    helperText: 'Indian: SYMBOL.NS (NSE) or SYMBOL.BO (BSE)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: quantityController,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: buyPriceController,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Buy price'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: currentPriceController,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Current price'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: _saving ? 'Saving…' : 'Save stock',
                  onPressed: _saving ? null : saveStock,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
