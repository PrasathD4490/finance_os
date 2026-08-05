import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'finance_service.dart';

/// Syncs next EMI + bank total to the Android home-screen widget.
class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();

  static const androidName = 'FinanceOsWidgetProvider';
  static const qualifiedAndroidName =
      'com.prasath.finance_os.FinanceOsWidgetProvider';

  Future<void> update() async {
    if (kIsWeb) return;
    try {
      final finance = FinanceService();
      final next = finance.nextEmi;
      final bank = finance.getBankBalance();

      var nextLine = 'No active EMI';
      var dueLine = 'Add a loan to track dues';
      if (next != null) {
        nextLine = '${next.loanName} · ₹${next.emi.toStringAsFixed(0)}';
        dueLine = finance.emiDueLabel(next);
      }

      await HomeWidget.saveWidgetData<String>('title', 'FinanceOS');
      await HomeWidget.saveWidgetData<String>(
        'bank',
        'Banks ₹${bank.toStringAsFixed(0)}',
      );
      await HomeWidget.saveWidgetData<String>('next_emi', nextLine);
      await HomeWidget.saveWidgetData<String>('due', dueLine);

      await HomeWidget.updateWidget(
        name: androidName,
        androidName: androidName,
        qualifiedAndroidName: qualifiedAndroidName,
      );
    } catch (e, st) {
      debugPrint('HomeWidget update skipped: $e\n$st');
    }
  }
}
