import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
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
  State<EditTransactionPage> createState() => _EditTransactionPageState();
}

class _EditTransactionPageState extends State<EditTransactionPage> {
  late TextEditingController titleController;
  late TextEditingController amountController;
  late bool isIncome;
  late String category;
  late DateTime selectedDate;
  final TransactionService _service = TransactionService();

  final categories = [
    'General',
    'Salary',
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Investment',
    'Entertainment',
    'Medical',
    'Education',
  ];

  @override
  void initState() {
    super.initState();
    titleController =
        TextEditingController(text: widget.transaction.title);
    amountController =
        TextEditingController(text: widget.transaction.amount.toString());
    isIncome = widget.transaction.isIncome;
    category = widget.transaction.category;
    selectedDate = widget.transaction.date;
  }

  Future<void> save() async {
    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text);

    if (title.isEmpty || amount == null || amount <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid title and amount.'),
        ),
      );
      return;
    }

    await _service.updateTransaction(
      widget.index,
      TransactionModel(
        title: title,
        amount: amount,
        isIncome: isIncome,
        date: selectedDate,
        category: category,
      ),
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
    return FosScaffold(
      title: 'Edit transaction',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isIncome,
                  title: Text(isIncome ? 'Income' : 'Expense'),
                  onChanged: (v) => setState(() => isIncome = v),
                ),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: 'Update transaction',
                  onPressed: save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
