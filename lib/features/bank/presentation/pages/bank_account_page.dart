import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/bank_account_box.dart';
import '../../../../database/models/bank_account_model.dart';
import '../../../../services/bank_account_service.dart';
import 'add_bank_account_page.dart';
import 'edit_bank_account_page.dart';
import 'bank_transfer_page.dart';
import 'transfer_history_page.dart';

class BankAccountPage extends StatelessWidget {
  BankAccountPage({super.key});

  final BankAccountService _service = BankAccountService();

  Future<void> deleteAccount(int index) async {
    await _service.deleteAccount(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text("Bank Accounts"),
  actions: [
    IconButton(
      icon: const Icon(Icons.swap_horiz),
      tooltip: "Transfer Money",
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const BankTransferPage(),
          ),
        );
      },
    ),
    IconButton(
      icon: const Icon(Icons.history),
      tooltip: "Transfer History",
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TransferHistoryPage(),
          ),
        );
      },
    ),
  ],
),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddBankAccountPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: BankAccountBox.box.listenable(),
        builder: (context, box, _) {
          final List<BankAccountModel> accounts =
              box.values.toList();

          if (accounts.isEmpty) {
            return const Center(
              child: Text("No Bank Accounts Added"),
            );
          }

          return ListView.builder(
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditBankAccountPage(
                          index: index,
                          account: account,
                        ),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    child: Text(
                      account.bankName
                          .substring(0, 1)
                          .toUpperCase(),
                    ),
                  ),
                  title: Text(account.bankName),
                  subtitle: Text(
                    "${account.accountType}\n"
                    "A/C : ${account.accountNumber}\n"
                    "₹${account.balance.toStringAsFixed(2)}",
                  ),
                  trailing: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      if (account.isPrimary)
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await deleteAccount(index);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}