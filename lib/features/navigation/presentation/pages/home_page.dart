import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../loans/presentation/pages/loan_page.dart';
import '../../../emi/presentation/pages/emi_page.dart';
import '../../../stocks/presentation/pages/stock_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  static const _tones = [
    FosTone.home,
    FosTone.loans,
    FosTone.emi,
    FosTone.stocks,
    FosTone.profile,
  ];

  Widget _pageForIndex(int index) {
    switch (index) {
      case 0:
        return DashboardPage(key: const PageStorageKey('tab_home'));
      case 1:
        return LoanPage(key: const PageStorageKey('tab_loans'));
      case 2:
        return const EMIPage(key: PageStorageKey('tab_emi'));
      case 3:
        return const StockPage(key: PageStorageKey('tab_stocks'));
      case 4:
      default:
        return const ProfilePage(key: PageStorageKey('tab_profile'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = _tones[selectedIndex.clamp(0, _tones.length - 1)];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.02, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: _pageForIndex(selectedIndex),
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: tone.accent.withValues(alpha: isDark ? 0.28 : 0.18),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? tone.accent
                  : (isDark ? AppColors.darkMuted : AppColors.muted),
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected
                  ? tone.accent
                  : (isDark ? AppColors.darkMuted : AppColors.muted),
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            if (index == selectedIndex) return;
            setState(() => selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_outlined),
              selectedIcon: Icon(Icons.account_balance_rounded),
              label: 'Loans',
            ),
            NavigationDestination(
              icon: Icon(Icons.payments_outlined),
              selectedIcon: Icon(Icons.payments_rounded),
              label: 'EMI',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_outlined),
              selectedIcon: Icon(Icons.show_chart_rounded),
              label: 'Stocks',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
