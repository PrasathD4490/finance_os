import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/bank_transfer_box.dart';
import '../../../../services/bank_transfer_service.dart';

class TransferHistoryPage extends StatelessWidget {
  TransferHistoryPage({super.key});

  final BankTransferService service =
      BankTransferService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transfer History"),
      ),
      body: ValueListenableBuilder(
        valueListenable:
            BankTransferBox.box.listenable(),
        builder: (context, _, _) {
          final transfers = service.getTransfers();

          if (transfers.isEmpty) {
            return const Center(
              child: Text(
                "No Transfers Yet",
              ),
            );
          }

          return ListView.builder(
            itemCount: transfers.length,
            itemBuilder: (context, index) {
              final transfer =
                  transfers.reversed.toList()[index];

              return ListTile(
                leading: const Icon(
                  Icons.swap_horiz,
                ),
                title: Text(
                  "${transfer.from} → ${transfer.to}",
                ),
                subtitle: Text(
                  transfer.date.toString(),
                ),
                trailing: Text(
                  "₹${transfer.amount.toStringAsFixed(2)}",
                ),
              );
            },
          );
        },
      ),
    );
  }
}