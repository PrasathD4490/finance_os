import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/notification/notification_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _service = NotificationService.instance;

  Future<void> _sendTest() async {
    final result = await _service.showNotification(
      title: 'FinanceOS',
      body: 'Test notification — if you see this in the shade, alerts work.',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_service.lastMessage ?? result.name),
        duration: const Duration(seconds: 4),
      ),
    );
    setState(() {});
  }

  Future<void> _sendEmiTest() async {
    final result = await _service.showEmiReminder(
      loanName: 'Sample Loan',
      lenderName: 'Demo Bank',
      amount: 5000,
      dueLabel: 'Due in 3 days',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_service.lastMessage ?? result.name),
        duration: const Duration(seconds: 4),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _service.isEnabled;
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Notifications',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Row(
              children: [
                FosIconBadge(
                  icon: enabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_outlined,
                  color: enabled ? AppColors.mint : AppColors.coral,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status', style: theme.textTheme.titleMedium),
                      Text(
                        enabled
                            ? 'App alerts are ON — allow phone permission when asked'
                            : 'Disabled in Settings — turn on to receive reminders',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_service.lastMessage != null) ...[
            const SizedBox(height: AppSpacing.sm),
            FosSurface(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FosIconBadge(
                    icon: Icons.info_outline_rounded,
                    color: AppColors.brass,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _service.lastMessage!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const FosSectionHeader(
            title: 'Test alerts',
            subtitle: 'Pull down the notification shade after tapping',
          ),
          FosPrimaryButton(
            label: 'Send test notification',
            icon: Icons.notifications_outlined,
            onPressed: _sendTest,
          ),
          const SizedBox(height: AppSpacing.sm),
          FosSecondaryButton(
            label: 'Send test EMI reminder',
            icon: Icons.payments_outlined,
            onPressed: _sendEmiTest,
          ),
        ],
      ),
    );
  }
}
