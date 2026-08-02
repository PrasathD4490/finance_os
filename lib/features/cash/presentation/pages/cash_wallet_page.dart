import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/cash_wallet_box.dart';
import '../../../../services/cash_wallet_service.dart';

class CashWalletPage extends StatelessWidget {
  CashWalletPage({super.key});

  final CashWalletService service = CashWalletService();

  Future<void> _changeBalance(
    BuildContext context,
    bool isDeposit,
  ) async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(
            isDeposit ? "Add Cash" : "Withdraw Cash",
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Amount",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount =
                    double.tryParse(controller.text) ?? 0;

                double balance = service.getBalance();

                if (isDeposit) {
                  balance += amount;
                } else {
                  balance -= amount;

                  if (balance < 0) {
                    balance = 0;
                  }
                }

                await service.updateBalance(balance);

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cash Wallet"),
      ),

      body: ValueListenableBuilder(
        valueListenable: CashWalletBox.box.listenable(),
        builder: (_, _, _) {
          return Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  size: 80,
                  color: Colors.green,
                ),

                const SizedBox(height: 20),

                const Text(
                  "Available Cash",
                  style: TextStyle(fontSize: 18),
                ),

                const SizedBox(height: 10),

                Text(
                  "₹${service.getBalance().toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () =>
                          _changeBalance(context, true),
                      icon: const Icon(Icons.add),
                      label: const Text("Add"),
                    ),

                    const SizedBox(width: 20),

                    ElevatedButton.icon(
                      onPressed: () =>
                          _changeBalance(context, false),
                      icon: const Icon(Icons.remove),
                      label: const Text("Withdraw"),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}