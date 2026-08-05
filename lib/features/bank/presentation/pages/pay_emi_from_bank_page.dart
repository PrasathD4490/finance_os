import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/loan_box.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/bank_account_service.dart';
import '../../../../services/money_transfer_service.dart';

class PayEmiFromBankPage extends StatefulWidget {
  final int? initialLoanIndex;

  const PayEmiFromBankPage({super.key, this.initialLoanIndex});

  @override
  State<PayEmiFromBankPage> createState() => _PayEmiFromBankPageState();
}

class _PayEmiFromBankPageState extends State<PayEmiFromBankPage> {
  final _banks = BankAccountService();
  final _transfer = MoneyTransferService();
  final _amountController = TextEditingController();

  int? _bankIndex;
  int? _loanIndex;
  bool _paying = false;

  @override
  void initState() {
    super.initState();
    _bankIndex = _banks.primaryIndex;
    final loans = _activeLoans;
    if (loans.isEmpty) return;

    MapEntry<int, LoanModel>? selected;
    final preferred = widget.initialLoanIndex;
    if (preferred != null) {
      for (final e in loans) {
        if (e.key == preferred) {
          selected = e;
          break;
        }
      }
    }
    selected ??= loans.first;
    _loanIndex = selected.key;
    _amountController.text = selected.value.emi.toStringAsFixed(2);
  }

  List<MapEntry<int, LoanModel>> get _activeLoans {
    final list = <MapEntry<int, LoanModel>>[];
    final values = LoanBox.box.values.toList();
    for (var i = 0; i < values.length; i++) {
      final loan = values[i];
      if (loan.status == 'Active' && loan.remainingMonths > 0) {
        list.add(MapEntry(i, loan));
      }
    }
    return list;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final loans = _activeLoans;
    final bankIndex = _bankIndex;
    final loanIndex = _loanIndex;
    if (bankIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a bank account.')),
      );
      return;
    }
    if (loanIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a loan.')),
      );
      return;
    }

    final loan = loans.firstWhere((e) => e.key == loanIndex).value;
    final amount = double.tryParse(_amountController.text) ?? 0;

    setState(() => _paying = true);
    try {
      await _transfer.payEmiFromBank(
        bankIndex: bankIndex,
        loanIndex: loanIndex,
        loan: loan,
        amount: amount,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Paid ₹${amount.toStringAsFixed(2)} for ${loan.loanName} '
            'from ${_banks.getAccounts()[bankIndex].bankName}.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = _banks.getAccounts();
    final loans = _activeLoans;
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Pay EMI from bank',
      tone: FosTone.loans,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Debit bank → update loan',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Uses your bank balance and records transfer history.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (accounts.isEmpty)
                  const Text('Add a bank account first.')
                else
                  DropdownButtonFormField<int>(
                    initialValue: _bankIndex,
                    decoration:
                        const InputDecoration(labelText: 'Pay from bank'),
                    items: List.generate(accounts.length, (i) {
                      final a = accounts[i];
                      final tag = a.isPrimary ? ' · Primary' : '';
                      return DropdownMenuItem(
                        value: i,
                        child: Text(
                          '${a.bankName}$tag · ₹${a.balance.toStringAsFixed(0)}',
                        ),
                      );
                    }),
                    onChanged: (v) => setState(() => _bankIndex = v),
                  ),
                const SizedBox(height: AppSpacing.md),
                if (loans.isEmpty)
                  const Text('No active loans to pay.')
                else
                  DropdownButtonFormField<int>(
                    initialValue: _loanIndex,
                    decoration: const InputDecoration(labelText: 'Loan'),
                    items: loans
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(
                              '${e.value.loanName} · EMI ₹${e.value.emi.toStringAsFixed(0)}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _loanIndex = v;
                        final loan =
                            loans.firstWhere((e) => e.key == v).value;
                        _amountController.text =
                            loan.emi.toStringAsFixed(2);
                      });
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    helperText: 'Full EMI, partial, or extra',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: _paying ? 'Paying…' : 'Pay from bank',
                  icon: Icons.payment_outlined,
                  onPressed: _paying || accounts.isEmpty || loans.isEmpty
                      ? null
                      : _pay,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
