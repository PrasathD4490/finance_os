import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/hive_boxes.dart';
import 'models/budget_model.dart';
import 'models/goal_model.dart';
import 'models/loan_model.dart';
import 'models/bank_account_model.dart';
import 'models/stock_model.dart';
import 'models/transaction_model.dart';
import 'models/cash_wallet_model.dart';
import 'models/cash_transaction_model.dart';
import 'models/bank_transfer_model.dart';
import 'models/monthly_report_model.dart';
import '../services/stock_history_service.dart';
import '../services/khata_service.dart';

class DatabaseService {
  static Future<void> initialize() async {
    await Hive.initFlutter();

    Hive.registerAdapter(LoanModelAdapter());
    Hive.registerAdapter(StockModelAdapter());
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(GoalModelAdapter());
    Hive.registerAdapter(BankAccountModelAdapter());
    Hive.registerAdapter(CashWalletModelAdapter());
    Hive.registerAdapter(CashTransactionModelAdapter());
    Hive.registerAdapter(BankTransferModelAdapter());
    Hive.registerAdapter(MonthlyReportModelAdapter());


    await Hive.openBox<LoanModel>(HiveBoxes.loans);
    await Hive.openBox<StockModel>(HiveBoxes.stocks);
    await Hive.openBox<TransactionModel>(HiveBoxes.transactions);
    await Hive.openBox<BudgetModel>(HiveBoxes.budgets);
    await Hive.openBox<GoalModel>(HiveBoxes.goals);
    await Hive.openBox<BankAccountModel>('bank_accounts');
    await Hive.openBox<CashWalletModel>('cash_wallet');
    await Hive.openBox<CashTransactionModel>('cash_transactions');
    await Hive.openBox<BankTransferModel>('bank_transfers');
    await Hive.openBox<MonthlyReportModel>('monthly_reports',);
    await Hive.openBox('theme');
    await Hive.openBox(StockHistoryService.boxName);
    await Hive.openBox(KhataService.boxName);
  }
}
