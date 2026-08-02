import 'package:flutter/material.dart';

import '../../../../services/bank_account_service.dart';
import '../../../../services/money_transfer_service.dart';

class BankTransferPage extends StatefulWidget {
  const BankTransferPage({super.key});

  @override
  State<BankTransferPage> createState() =>
      _BankTransferPageState();
}

class _BankTransferPageState
    extends State<BankTransferPage> {
  final MoneyTransferService transferService =
      MoneyTransferService();

  final BankAccountService bankService =
      BankAccountService();

  final TextEditingController amountController =
      TextEditingController();

  bool bankToCash = true;

  int selectedBank = 0;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> transfer() async {
    final amount =
        double.tryParse(amountController.text) ?? 0;

    bool success;

    if (bankToCash) {
      success =
          await transferService.bankToCash(
        bankIndex: selectedBank,
        amount: amount,
      );
    } else {
      success =
          await transferService.cashToBank(
        bankIndex: selectedBank,
        amount: amount,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "Transfer Successful"
              : "Transfer Failed",
        ),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Money Transfer"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: Text(
                bankToCash
                    ? "Bank → Cash"
                    : "Cash → Bank",
              ),
              value: bankToCash,
              onChanged: (value) {
                setState(() {
                  bankToCash = value;
                });
              },
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<int>(
              initialValue: selectedBank,
              decoration: const InputDecoration(
                labelText: "Bank Account",
                border: OutlineInputBorder(),
              ),
              items: List.generate(
                accounts.length,
                (index) => DropdownMenuItem(
                  value: index,
                  child: Text(
                    accounts[index].bankName,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value != null) {
                  selectedBank = value;
                }
              },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: amountController,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: transfer,
                child: const Text(
                  "Transfer",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}