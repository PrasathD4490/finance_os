import 'package:flutter/material.dart';
import 'package:finance_os/core/theme/app_colors.dart';
import 'package:finance_os/core/theme/fos_tone.dart';
import 'package:finance_os/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:finance_os/features/emi/presentation/pages/emi_page.dart';
import 'package:finance_os/features/loans/presentation/pages/loan_page.dart';
import 'package:finance_os/features/profile/presentation/pages/profile_page.dart';
import 'package:finance_os/features/stocks/presentation/pages/stock_page.dart';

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
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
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
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.line.withValues(alpha: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.1),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                selected: selectedIndex == 0,
                accent: tone.accent,
                onTap: () => setState(() => selectedIndex = 0),
              ),
              _NavItem(
                icon: Icons.account_balance_outlined,
                activeIcon: Icons.account_balance_rounded,
                label: 'Loans',
                selected: selectedIndex == 1,
                accent: tone.accent,
                onTap: () => setState(() => selectedIndex = 1),
              ),
              _NavItem(
                icon: Icons.calendar_month_outlined,
                activeIcon: Icons.calendar_month_rounded,
                label: 'EMI',
                selected: selectedIndex == 2,
                accent: tone.accent,
                onTap: () => setState(() => selectedIndex = 2),
              ),
              _NavItem(
                icon: Icons.show_chart_outlined,
                activeIcon: Icons.show_chart_rounded,
                label: 'Stocks',
                selected: selectedIndex == 3,
                accent: tone.accent,
                onTap: () => setState(() => selectedIndex = 3),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'You',
                selected: selectedIndex == 4,
                accent: tone.accent,
                onTap: () => setState(() => selectedIndex = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idle = isDark ? AppColors.darkMuted : AppColors.muted;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: isDark ? 0.22 : 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 22,
                color: selected ? accent : idle,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? accent : idle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
