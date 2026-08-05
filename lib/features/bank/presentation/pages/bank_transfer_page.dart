import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/bank_account_service.dart';
import '../../../../services/money_transfer_service.dart';

class BankTransferPage extends StatefulWidget {
  const BankTransferPage({super.key});

  @override
  State<BankTransferPage> createState() => _BankTransferPageState();
}

class _BankTransferPageState extends State<BankTransferPage> {
  final MoneyTransferService transferService = MoneyTransferService();
  final BankAccountService bankService = BankAccountService();
  final TextEditingController amountController = TextEditingController();
  bool bankToCash = true;
  late int selectedBank;

  @override
  void initState() {
    super.initState();
    selectedBank = bankService.primaryIndex ?? 0;
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> transfer() async {
    final accounts = bankService.getAccounts();

    if (accounts.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a bank account first.')),
      );
      return;
    }

    if (selectedBank < 0 || selectedBank >= accounts.length) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a bank account.')),
      );
      return;
    }

    final amount = double.tryParse(amountController.text);
    if (amount == null || amount <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount.')),
      );
      return;
    }

    final success = bankToCash
        ? await transferService.bankToCash(
            bankIndex: selectedBank,
            amount: amount,
          )
        : await transferService.cashToBank(
            bankIndex: selectedBank,
            amount: amount,
          );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Transfer Successful' : 'Transfer Failed'),
      ),
    );

    if (success) {
      amountController.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = bankService.getAccounts();

    if (accounts.isEmpty) {
      return FosScaffold(
        title: 'Money Transfer',
        body: const Center(child: Text('No bank accounts available.')),
      );
    }

    if (selectedBank >= accounts.length) {
      selectedBank = 0;
    }

    return FosScaffold(
      title: 'Money Transfer',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(bankToCash ? 'Bank → Cash' : 'Cash → Bank'),
                  value: bankToCash,
                  onChanged: (value) => setState(() => bankToCash = value),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  initialValue: selectedBank,
                  decoration:
                      const InputDecoration(labelText: 'Bank account'),
                  items: List.generate(
                    accounts.length,
                    (index) => DropdownMenuItem(
                      value: index,
                      child: Text(accounts[index].bankName),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedBank = value);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(label: 'Transfer', onPressed: transfer),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
