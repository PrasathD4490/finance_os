import 'package:flutter/material.dart';

import '../../../../services/theme_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final ThemeService themeService = ThemeService.instance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeService,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text("Settings")),
          body: ListView(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: const Text("Dark Mode"),
                subtitle: const Text("Enable dark theme"),
                value: themeService.isDark,
                onChanged: (value) {
                  themeService.toggleTheme(value);
                },
              ),

              const Divider(),

              SwitchListTile(
                secondary: const Icon(Icons.notifications),
                title: const Text("Notifications"),
                subtitle: const Text("Enable reminders"),
                value: true,
                onChanged: (_) {},
              ),

              const Divider(),

              const AboutListTile(
                icon: Icon(Icons.info),
                applicationName: "FinanceOS",
                applicationVersion: "1.0.0",
                applicationLegalese: "© 2026 FinanceOS",
                aboutBoxChildren: [
                  Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      "FinanceOS is a personal finance management application "
                      "that helps users manage bank accounts, cash wallets, "
                      "loans, EMIs, stocks, budgets, goals, reports, and financial analytics in one place.",
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
