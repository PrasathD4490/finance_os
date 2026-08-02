import 'package:hive_flutter/hive_flutter.dart';

import '../models/cash_wallet_model.dart';

class CashWalletBox {
  static Box<CashWalletModel> get box =>
      Hive.box<CashWalletModel>('cash_wallet');
}