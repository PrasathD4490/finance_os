import '../database/models/cash_wallet_model.dart';
import '../repositories/cash_wallet_repository.dart';

class CashWalletService {
  final CashWalletRepository _repository =
      CashWalletRepository();

  double getBalance() {
    final wallets = _repository.getWallets();

    if (wallets.isEmpty) {
      return 0;
    }

    return wallets.first.balance;
  }

  Future<void> updateBalance(
    double balance,
  ) async {
    await _repository.saveWallet(
      CashWalletModel(
        balance: balance,
        lastUpdated: DateTime.now(),
      ),
    );
  }
}