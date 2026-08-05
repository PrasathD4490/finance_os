import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';

enum NotifyResult { shown, disabled, permissionDenied, failed }

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _enabledKey = 'notifications_enabled';

  final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  /// Last user-facing result (for snackbars / UI proof).
  String? lastMessage;

  bool get isEnabled {
    if (!Hive.isBoxOpen('theme')) return true;
    final box = Hive.box('theme');
    return box.get(_enabledKey, defaultValue: true) as bool;
  }

  Future<void> setEnabled(bool value) async {
    if (!Hive.isBoxOpen('theme')) return;
    final box = Hive.box('theme');
    await box.put(_enabledKey, value);
    if (value) {
      await requestPermission();
    }
  }

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await notifications.initialize(settings);
    await requestPermission();
  }

  Future<bool> requestPermission() async {
    final android = notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final granted = await android.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<NotifyResult> showNotification({
    required String title,
    required String body,
  }) async {
    if (!isEnabled) {
      lastMessage = 'Notifications are disabled in Settings.';
      return NotifyResult.disabled;
    }

    final allowed = await requestPermission();
    if (!allowed) {
      lastMessage =
          'Notification permission denied. Enable it in phone Settings.';
      return NotifyResult.permissionDenied;
    }

    const androidDetails = AndroidNotificationDetails(
      'finance_os_channel',
      'FinanceOS Notifications',
      channelDescription: 'Finance reminders',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const details = NotificationDetails(android: androidDetails);

    try {
      await notifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
      );
      lastMessage =
          'Shown on this phone now: "$title" — check the notification shade.';
      return NotifyResult.shown;
    } catch (e) {
      lastMessage = 'Failed to show notification: $e';
      return NotifyResult.failed;
    }
  }

  Future<NotifyResult> showEmiReminder({
    required String loanName,
    required String lenderName,
    required double amount,
    required String dueLabel,
  }) async {
    return showNotification(
      title: 'EMI Reminder · $loanName',
      body:
          '$lenderName — EMI ₹${amount.toStringAsFixed(2)} · $dueLabel. '
          'Open FinanceOS to pay.',
    );
  }

  Future<NotifyResult> showBudgetAlert(
    double spent,
    double budget,
  ) async {
    return showNotification(
      title: 'Budget Alert',
      body:
          "You've spent ₹${spent.toStringAsFixed(2)} out of ₹${budget.toStringAsFixed(2)}.",
    );
  }
}
