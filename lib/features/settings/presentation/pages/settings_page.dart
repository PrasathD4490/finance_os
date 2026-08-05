import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/mpin_service.dart';
import '../../../../services/notification/notification_service.dart';
import '../../../../services/theme_service.dart';
import '../../../auth/presentation/pages/mpin_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final ThemeService themeService = ThemeService.instance;
  final MpinService mpin = MpinService.instance;
  final AuthService auth = AuthService();
  bool notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    notificationsEnabled = NotificationService.instance.isEnabled;
  }

  Future<void> _disableMpin() async {
    final controller = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable MPIN'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          decoration: const InputDecoration(
            labelText: 'Enter current MPIN',
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Disable'),
          ),
        ],
      ),
    );

    if (pin == null || !mounted) return;

    try {
      await mpin.disable(pin);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('MPIN disabled')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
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
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeService, mpin]),
      builder: (context, _) {
        return FosScaffold(
          title: 'Settings',
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              FosSurface(
                child: SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Comfortable evening viewing'),
                  value: themeService.isDark,
                  onChanged: themeService.toggleTheme,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FosSurface(
                child: SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Notifications'),
                  subtitle: const Text('Enable reminders'),
                  value: notificationsEnabled,
                  onChanged: (value) async {
                    await NotificationService.instance.setEnabled(value);
                    if (value) {
                      await NotificationService.instance.requestPermission();
                    }
                    setState(() => notificationsEnabled = value);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FosSurface(
                onTap: () async {
                  await NotificationService.instance.showNotification(
                    title: 'FinanceOS',
                    body: 'Settings test — notifications are working.',
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        NotificationService.instance.lastMessage ??
                            'Check the notification shade',
                      ),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                },
                child: const ListTile(
                  leading: Icon(Icons.notification_add_outlined),
                  title: Text('Send test notification'),
                  subtitle: Text('Shows an alert on this phone now'),
                  trailing: Icon(Icons.send_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FosSurface(
                onTap: () {
                  Navigator.push(
                    context,
                    fosRoute(const NotificationsPage()),
                  );
                },
                child: const ListTile(
                  leading: Icon(Icons.campaign_outlined),
                  title: Text('Notification center'),
                  subtitle: Text('More tests and status'),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(
                title: 'Security',
                subtitle: 'MPIN unlocks this device after sign-in',
              ),
              FosSurface(
                onTap: () async {
                  if (!mpin.hasMpin) {
                    await Navigator.push(
                      context,
                      fosRoute(const MpinPage(mode: MpinMode.setup)),
                    );
                  } else {
                    await Navigator.push(
                      context,
                      fosRoute(const MpinPage(mode: MpinMode.change)),
                    );
                  }
                  if (mounted) setState(() {});
                },
                child: ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: Text(mpin.hasMpin ? 'Change MPIN' : 'Set up MPIN'),
                  subtitle: Text(
                    mpin.hasMpin
                        ? 'Update your 4-digit unlock code'
                        : 'Create a 4-digit unlock code',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              if (mpin.hasMpin) ...[
                const SizedBox(height: AppSpacing.sm),
                FosSurface(
                  onTap: _disableMpin,
                  child: const ListTile(
                    leading: Icon(Icons.lock_open_outlined),
                    title: Text('Disable MPIN'),
                    subtitle: Text('Require email login only'),
                    trailing: Icon(Icons.chevron_right_rounded),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FosSurface(
                child: AboutListTile(
                  icon: const Icon(Icons.info_outline_rounded),
                  applicationName: 'FinanceOS',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© 2026 FinanceOS',
                  aboutBoxChildren: const [
                    Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        'FinanceOS is a personal finance management application '
                        'that helps users manage bank accounts, cash wallets, '
                        'loans, EMIs, stocks, budgets, goals, reports, and financial analytics in one place.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FosSecondaryButton(
                label: 'Log out',
                icon: Icons.logout_rounded,
                onPressed: _logout,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'App id is com.prasath.finance_os (not com.example) to reduce bank-app sideload flags.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
