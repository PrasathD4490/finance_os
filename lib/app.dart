import 'package:flutter/material.dart';

import 'features/auth/presentation/pages/auth_wrapper.dart';
import 'features/navigation/presentation/pages/home_page.dart';
import 'services/theme_service.dart';

class FinanceOSApp extends StatefulWidget {
  const FinanceOSApp({super.key});

  @override
  State<FinanceOSApp> createState() => _FinanceOSAppState();
}

class _FinanceOSAppState extends State<FinanceOSApp> {
  final ThemeService _themeService =
    ThemeService.instance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeService,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FinanceOS',

          themeMode: _themeService.themeMode,

          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
            brightness: Brightness.light,
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
            brightness: Brightness.dark,
          ),

          home: const AuthWrapper(),
        );
      },
    );
  }
}

class FinanceOSHome extends StatelessWidget {
  const FinanceOSHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomePage();
  }
}