import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/transaction_box.dart';
import '../../../../database/models/transaction_model.dart';
import '../../../../services/transaction_service.dart';
import 'add_transaction_page.dart';
import 'edit_transaction_page.dart';
import 'transaction_details_page.dart';

class TransactionPage extends StatelessWidget {
  TransactionPage({super.key});

  final TransactionService _service = TransactionService();

  Future<void> deleteTransaction(int index) async {
    await _service.deleteTransaction(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
      ),
      body: ValueListenableBuilder(
        valueListenable: TransactionBox.box.listenable(),
        builder: (context, box, _) {
          final List<TransactionModel> transactions =
              box.values.toList();

          if (transactions.isEmpty) {
            return const Center(
              child: Text("No Transactions"),
            );
          }

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TransactionDetailsPage(
                          transaction: transaction,
                        ),
                      ),
                    );
                  },
                  onLongPress: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditTransactionPage(
                          index: index,
                          transaction: transaction,
                        ),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor:
                        transaction.isIncome
                            ? Colors.green
                            : Colors.red,
                    child: Icon(
                      transaction.isIncome
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(transaction.title),
                  subtitle: Text(
                    "${transaction.category}\n"
                    "${transaction.date.day}/${transaction.date.month}/${transaction.date.year}",
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        "₹${transaction.amount.toStringAsFixed(2)}",
                        style: TextStyle(
                          color:
                              transaction.isIncome
                                  ? Colors.green
                                  : Colors.red,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () =>
                            deleteTransaction(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton:
          FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddTransactionPage(),
            ),
          );
        },
      ),
    );
  }
}