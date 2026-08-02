import 'package:flutter/material.dart';

import '../../../bank/presentation/pages/bank_account_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget menuTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Finance Hub")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          menuTile(context, Icons.account_balance, "Bank Accounts", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BankAccountPage()),
            );
          }),

          menuTile(context, Icons.account_balance_wallet, "Cash Wallet", () {}),

          menuTile(context, Icons.flag, "Goals", () {}),

          menuTile(context, Icons.pie_chart, "Budgets", () {}),

          menuTile(context, Icons.settings, "Settings", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            );
          }),
        ],
      ),
    );
  }
}
