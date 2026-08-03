import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance =
      NotificationService._();

  static const _enabledKey = 'notifications_enabled';

  final FlutterLocalNotificationsPlugin
      notifications =
      FlutterLocalNotificationsPlugin();

  bool get isEnabled {
    if (!Hive.isBoxOpen('theme')) return true;
    final box = Hive.box('theme');
    return box.get(_enabledKey, defaultValue: true) as bool;
  }

  Future<void> setEnabled(bool value) async {
    if (!Hive.isBoxOpen('theme')) return;
    final box = Hive.box('theme');
    await box.put(_enabledKey, value);
  }

  Future<void> initialize() async {
    const android =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings =
        InitializationSettings(
      android: android,
    );

    await notifications.initialize(
      settings,
    );
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!isEnabled) return;

    const androidDetails =
        AndroidNotificationDetails(
      'finance_os_channel',
      'FinanceOS Notifications',
      channelDescription:
          'Finance reminders',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details =
        NotificationDetails(
      android: androidDetails,
    );

    await notifications.show(
      DateTime.now()
          .millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  Future<void> showEmiReminder(
    String loanName,
    double amount,
  ) async {
    await showNotification(
      title: "EMI Reminder",
      body:
          "$loanName EMI of ₹${amount.toStringAsFixed(2)} is due.",
    );
  }

  Future<void> showBudgetAlert(
    double spent,
    double budget,
  ) async {
    await showNotification(
      title: "Budget Alert",
      body:
          "You've spent ₹${spent.toStringAsFixed(2)} out of ₹${budget.toStringAsFixed(2)}.",
    );
  }
}
