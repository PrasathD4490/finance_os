import 'package:flutter/material.dart';

import '../../../../database/models/transaction_model.dart';
import '../../../../services/transaction_service.dart';

class EditTransactionPage extends StatefulWidget {
  final int index;
  final TransactionModel transaction;

  const EditTransactionPage({
    super.key,
    required this.index,
    required this.transaction,
  });

  @override
  State<EditTransactionPage> createState() =>
      _EditTransactionPageState();
}

class _EditTransactionPageState
    extends State<EditTransactionPage> {
  late TextEditingController titleController;
  late TextEditingController amountController;

  late bool isIncome;
  late String category;
  late DateTime selectedDate;

  final TransactionService _service =
      TransactionService();

  final categories = [
    "General",
    "Salary",
    "Food",
    "Travel",
    "Shopping",
    "Bills",
    "Investment",
    "Entertainment",
    "Medical",
    "Education",
  ];

  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(
            text: widget.transaction.title);

    amountController =
        TextEditingController(
            text: widget.transaction.amount
                .toString());

    isIncome = widget.transaction.isIncome;
    category = widget.transaction.category;
    selectedDate = widget.transaction.date;
  }

  Future<void> save() async {
    final transaction =
        TransactionModel(
      title: titleController.text,
      amount: double.parse(
          amountController.text),
      isIncome: isIncome,
      date: selectedDate,
      category: category,
    );

    await _service.updateTransaction(
      widget.index,
      transaction,
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Edit Transaction"),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration:
                  const InputDecoration(
                labelText: "Title",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller:
                  amountController,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText: "Amount",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            SwitchListTile(
              value: isIncome,
              title: Text(isIncome
                  ? "Income"
                  : "Expense"),
              onChanged: (v) {
                setState(() {
                  isIncome = v;
                });
              },
            ),

            DropdownButtonFormField(
              initialValue: category,
              items: categories
                  .map(
                    (e) =>
                        DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                setState(() {
                  category = v!;
                });
              },
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: save,
              child: const Text(
                  "Update Transaction"),
            ),
          ],
        ),
      ),
    );
  }
}