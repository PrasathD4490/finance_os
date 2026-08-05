import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/utils/time_greeting.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/auth_service.dart';
import '../../../bank/presentation/pages/bank_account_page.dart';
import '../../../budget/presentation/pages/budget_page.dart';
import '../../../cash/presentation/pages/cash_wallet_page.dart';
import '../../../goals/presentation/pages/goal_page.dart';
import '../../../khata/presentation/pages/khata_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../transactions/presentation/pages/transaction_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _auth = AuthService();

  Widget _item({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return FosSurface(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          FosIconBadge(icon: icon, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Future<void> _editName() async {
    final existing = _auth.currentUser?.displayName?.trim() ?? '';
    final controller = TextEditingController(text: existing);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Display name',
            hintText: 'How should we greet you?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) {
      controller.dispose();
      return;
    }
    try {
      await _auth.updateDisplayName(controller.text);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name updated.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need email and MPIN (if enabled) to get back in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _auth,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final name = _auth.greetingName;

        return FosScaffold(
          title: 'Finance Hub',
          tone: FosTone.profile,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              FosSurface(
                emphasized: true,
                onTap: _editName,
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.person_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${TimeGreeting.fromNow()}, $name',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap to edit your display name',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.edit_outlined, color: Colors.white70, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(title: 'Money spaces'),
              _item(
                context: context,
                icon: Icons.account_balance_rounded,
                title: 'Bank Accounts',
                subtitle: 'Balances and transfers',
                color: AppColors.brassDeep,
                onTap: () =>
                    Navigator.push(context, fosRoute(const BankAccountPage())),
              ),
              _item(
                context: context,
                icon: Icons.account_balance_wallet_rounded,
                title: 'Cash Wallet',
                subtitle: 'Physical cash on hand',
                color: AppColors.brass,
                onTap: () => Navigator.push(context, fosRoute(CashWalletPage())),
              ),
              _item(
                context: context,
                icon: Icons.menu_book_rounded,
                title: 'Khata book',
                subtitle: 'Friends give & take',
                color: AppColors.mint,
                onTap: () => Navigator.push(context, fosRoute(const KhataPage())),
              ),
              _item(
                context: context,
                icon: Icons.flag_rounded,
                title: 'Goals',
                subtitle: 'Targets and progress',
                color: AppColors.mint,
                onTap: () => Navigator.push(context, fosRoute(GoalPage())),
              ),
              _item(
                context: context,
                icon: Icons.pie_chart_outline_rounded,
                title: 'Budgets',
                subtitle: 'Category spending limits',
                color: AppColors.inkSoft,
                onTap: () => Navigator.push(context, fosRoute(BudgetPage())),
              ),
              _item(
                context: context,
                icon: Icons.swap_horiz_rounded,
                title: 'Transactions',
                subtitle: 'Income and expenses',
                color: isDark ? AppColors.brass : AppColors.ink,
                onTap: () =>
                    Navigator.push(context, fosRoute(TransactionPage())),
              ),
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(title: 'System'),
              _item(
                context: context,
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                subtitle: 'Alerts and reminders',
                color: AppColors.coral,
                onTap: () =>
                    Navigator.push(context, fosRoute(const NotificationsPage())),
              ),
              _item(
                context: context,
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Theme and preferences',
                color: AppColors.muted,
                onTap: () =>
                    Navigator.push(context, fosRoute(const SettingsPage())),
              ),
              const SizedBox(height: AppSpacing.md),
              FosSecondaryButton(
                label: 'Log out',
                icon: Icons.logout_rounded,
                onPressed: _logout,
              ),
            ],
          ),
        );
      },
    );
  }
}
