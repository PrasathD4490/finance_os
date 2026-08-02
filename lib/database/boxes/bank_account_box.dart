import 'package:hive_flutter/hive_flutter.dart';

import '../models/bank_account_model.dart';

class BankAccountBox {
  static Box<BankAccountModel> get box =>
      Hive.box<BankAccountModel>('bank_accounts');
}