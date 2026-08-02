import 'package:flutter/material.dart';

import '../../../../../database/models/bank_account_model.dart';
import '../../../../../services/bank_account_service.dart';

class EditBankAccountPage extends StatefulWidget {
  final int index;
  final BankAccountModel account;

  const EditBankAccountPage({
    super.key,
    required this.index,
    required this.account,
  });

  @override
  State<EditBankAccountPage> createState() =>
      _EditBankAccountPageState();
}

class _EditBankAccountPageState
    extends State<EditBankAccountPage> {
  late final TextEditingController _bankController;
  late final TextEditingController _accountController;
  late final TextEditingController _balanceController;
  late final TextEditingController _ifscController;
  late final TextEditingController _branchController;

  late String _accountType;
  late bool _isPrimary;

  final BankAccountService _service =
      BankAccountService();

  @override
  void initState() {
    super.initState();

    _bankController =
        TextEditingController(text: widget.account.bankName);

    _accountController =
        TextEditingController(text: widget.account.accountNumber);

    _balanceController =
        TextEditingController(text: widget.account.balance.toString());

    _ifscController =
        TextEditingController(text: widget.account.ifsc);

    _branchController =
        TextEditingController(text: widget.account.branch);

    _accountType = widget.account.accountType;
    _isPrimary = widget.account.isPrimary;
  }

  @override
  void dispose() {
    _bankController.dispose();
    _accountController.dispose();
    _balanceController.dispose();
    _ifscController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    await _service.updateAccount(
      widget.index,
      BankAccountModel(
        bankName: _bankController.text,
        accountNumber: _accountController.text,
        accountType: _accountType,
        balance:
            double.tryParse(_balanceController.text) ?? 0,
        ifsc: _ifscController.text,
        branch: _branchController.text,
        isPrimary: _isPrimary,
      ),
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget field(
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Bank Account")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          field(_bankController, "Bank Name", TextInputType.text),
          field(_accountController, "Account Number", TextInputType.number),

          DropdownButtonFormField<String>(
            initialValue: _accountType,
            decoration: const InputDecoration(
              labelText: "Account Type",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: "Savings", child: Text("Savings")),
              DropdownMenuItem(value: "Current", child: Text("Current")),
              DropdownMenuItem(value: "Salary", child: Text("Salary")),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _accountType = value;
                });
              }
            },
          ),

          const SizedBox(height: 16),

          field(_balanceController, "Balance", TextInputType.number),
          field(_ifscController, "IFSC", TextInputType.text),
          field(_branchController, "Branch", TextInputType.text),

          SwitchListTile(
            title: const Text("Primary Account"),
            value: _isPrimary,
            onChanged: (value) {
              setState(() {
                _isPrimary = value;
              });
            },
          ),

          ElevatedButton(
            onPressed: save,
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}