import 'package:flutter/material.dart';

import '../../../../database/models/transaction_model.dart';
import '../../../../services/transaction_service.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() =>
      _AddTransactionPageState();
}

class _AddTransactionPageState
    extends State<AddTransactionPage> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  bool _isIncome = true;

  String _category = "General";

  DateTime _selectedDate = DateTime.now();

  final TransactionService _service =
      TransactionService();

  final List<String> categories = [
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveTransaction() async {
    final title = _titleController.text.trim();

    final amount =
        double.tryParse(_amountController.text) ?? 0;

    if (title.isEmpty || amount <= 0) return;

    final transaction = TransactionModel(
      title: title,
      amount: amount,
      isIncome: _isIncome,
      date: _selectedDate,
      category: _category,
    );

    await _service.addTransaction(transaction);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget inputField(
    TextEditingController controller,
    String label,
    TextInputType type,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Transaction"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          inputField(
            _titleController,
            "Title",
            TextInputType.text,
          ),

          inputField(
            _amountController,
            "Amount",
            TextInputType.number,
          ),

          SwitchListTile(
            title: Text(
              _isIncome ? "Income" : "Expense",
            ),
            value: _isIncome,
            onChanged: (value) {
              setState(() {
                _isIncome = value;
              });
            },
          ),

          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: "Category",
              border: OutlineInputBorder(),
            ),
            items: categories
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _category = value!;
              });
            },
          ),

          const SizedBox(height: 20),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(),
            ),
            title: const Text("Date"),
            subtitle: Text(
              "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pickDate,
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveTransaction,
              child: const Text(
                "Save Transaction",
              ),
            ),
          ),
        ],
      ),
    );
  }
}