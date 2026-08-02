import 'package:hive_flutter/hive_flutter.dart';

import '../models/cash_transaction_model.dart';

class CashTransactionBox {
  static Box<CashTransactionModel> get box =>
      Hive.box<CashTransactionModel>('cash_transactions');
}