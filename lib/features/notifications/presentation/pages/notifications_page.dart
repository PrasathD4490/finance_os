import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/notification/notification_service.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = NotificationService.instance.isEnabled;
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
                            ? 'Notifications are enabled'
                            : 'Notifications are disabled in Settings',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FosPrimaryButton(
            label: 'Send test notification',
            icon: Icons.notifications_outlined,
            onPressed: () async {
              await NotificationService.instance.showNotification(
                title: 'FinanceOS',
                body: 'Notifications are working successfully!',
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    enabled
                        ? 'Test notification sent.'
                        : 'Notifications are disabled in Settings.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          FosSecondaryButton(
            label: 'Send test EMI reminder',
            icon: Icons.payments_outlined,
            onPressed: () async {
              await NotificationService.instance.showEmiReminder(
                'Sample Loan',
                5000,
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    enabled
                        ? 'EMI reminder sent.'
                        : 'Notifications are disabled in Settings.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
