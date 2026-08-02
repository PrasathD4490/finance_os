import '../database/boxes/cash_wallet_box.dart';
import '../database/models/cash_wallet_model.dart';

class CashWalletRepository {
  List<CashWalletModel> getWallets() {
    return CashWalletBox.box.values.toList();
  }

  Future<void> saveWallet(
    CashWalletModel wallet,
  ) async {
    if (CashWalletBox.box.isEmpty) {
      await CashWalletBox.box.add(wallet);
    } else {
      await CashWalletBox.box.putAt(0, wallet);
    }
  }
}