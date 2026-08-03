import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';

class EMIPage extends StatefulWidget {
  const EMIPage({super.key});

  @override
  State<EMIPage> createState() => _EMIPageState();
}

class _EMIPageState extends State<EMIPage> {
  final amountController = TextEditingController();
  final interestController = TextEditingController();
  final tenureController = TextEditingController();

  double emi = 0;
  double totalInterest = 0;
  double totalPayment = 0;

  void calculateEMI() {
    final principal = double.tryParse(amountController.text) ?? 0;
    final annualRate = double.tryParse(interestController.text) ?? 0;
    final months = int.tryParse(tenureController.text) ?? 0;

    if (principal <= 0 || annualRate <= 0 || months <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid loan amount, rate, and tenure.'),
        ),
      );
      return;
    }

    final monthlyRate = annualRate / 12 / 100;
    emi = principal *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);
    totalPayment = emi * months;
    totalInterest = totalPayment - principal;
    setState(() {});
  }

  @override
  void dispose() {
    amountController.dispose();
    interestController.dispose();
    tenureController.dispose();
    super.dispose();
  }

  Widget _result(String title, String value, IconData icon, Color color) {
    return FosMetricTile(
      label: title,
      value: value,
      icon: icon,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'EMI Calculator',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Plan a loan', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Estimate monthly installments before you commit.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Loan amount',
                    prefixIcon: Icon(Icons.currency_rupee_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: interestController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Interest rate (%)',
                    prefixIcon: Icon(Icons.percent_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: tenureController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tenure (months)',
                    prefixIcon: Icon(Icons.schedule_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: 'Calculate EMI',
                  icon: Icons.calculate_outlined,
                  onPressed: calculateEMI,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: Column(
              key: ValueKey('$emi-$totalInterest-$totalPayment'),
              children: [
                _result(
                  'Monthly EMI',
                  '₹${emi.toStringAsFixed(2)}',
                  Icons.payments_rounded,
                  AppColors.inkSoft,
                ),
                _result(
                  'Total interest',
                  '₹${totalInterest.toStringAsFixed(2)}',
                  Icons.trending_up_rounded,
                  AppColors.brass,
                ),
                _result(
                  'Total payment',
                  '₹${totalPayment.toStringAsFixed(2)}',
                  Icons.account_balance_wallet_rounded,
                  AppColors.mint,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
