import 'package:hive_flutter/hive_flutter.dart';

import '../models/bank_transfer_model.dart';

class BankTransferBox {
  static Box<BankTransferModel> get box =>
      Hive.box<BankTransferModel>('bank_transfers');
}
