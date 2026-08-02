import 'package:flutter/material.dart';

import '../../../../database/models/bank_account_model.dart';
import '../../../../services/bank_account_service.dart';

class AddBankAccountPage extends StatefulWidget {
  const AddBankAccountPage({super.key});

  @override
  State<AddBankAccountPage> createState() =>
      _AddBankAccountPageState();
}

class _AddBankAccountPageState
    extends State<AddBankAccountPage> {
  final _bankNameController =
      TextEditingController();

  final _accountNumberController =
      TextEditingController();

  final _ifscController =
      TextEditingController();

  final _branchController =
      TextEditingController();

  final _balanceController =
      TextEditingController();

  String _accountType = "Savings";

  bool _isPrimary = false;

  final BankAccountService _service =
      BankAccountService();

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    _branchController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> saveAccount() async {
    final account = BankAccountModel(
      bankName: _bankNameController.text,
      accountNumber:
          _accountNumberController.text,
      accountType: _accountType,
      balance:
          double.tryParse(
            _balanceController.text,
          ) ??
          0,
      ifsc: _ifscController.text,
      branch: _branchController.text,
      isPrimary: _isPrimary,
    );

    await _service.addAccount(account);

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
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border:
              const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Add Bank Account"),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          field(
            _bankNameController,
            "Bank Name",
            TextInputType.text,
          ),

          field(
            _accountNumberController,
            "Account Number",
            TextInputType.number,
          ),

          DropdownButtonFormField<String>(
            initialValue: _accountType,
            decoration:
                const InputDecoration(
                  labelText:
                      "Account Type",
                  border:
                      OutlineInputBorder(),
                ),
            items: const [
              DropdownMenuItem(
                value: "Savings",
                child: Text("Savings"),
              ),
              DropdownMenuItem(
                value: "Current",
                child: Text("Current"),
              ),
              DropdownMenuItem(
                value: "Salary",
                child: Text("Salary"),
              ),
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

          field(
            _balanceController,
            "Opening Balance",
            TextInputType.number,
          ),

          field(
            _ifscController,
            "IFSC Code",
            TextInputType.text,
          ),

          field(
            _branchController,
            "Branch",
            TextInputType.text,
          ),

          SwitchListTile(
            title: const Text(
              "Primary Account",
            ),
            value: _isPrimary,
            onChanged: (value) {
              setState(() {
                _isPrimary = value;
              });
            },
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: saveAccount,
              child: const Text(
                "Save Account",
              ),
            ),
          ),
        ],
      ),
    );
  }
}