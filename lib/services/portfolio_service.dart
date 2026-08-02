import '../database/boxes/stock_box.dart';
import '../database/models/stock_model.dart';

class PortfolioService {
  List<StockModel> getStocks() {
    return StockBox.box.values.toList();
  }

  double getTotalInvestment() {
    double total = 0;

    for (final stock in getStocks()) {
      total += stock.investment;
    }

    return total;
  }

  double getCurrentValue() {
    double total = 0;

    for (final stock in getStocks()) {
      total += stock.currentValue;
    }

    return total;
  }

  double getProfitLoss() {
    return getCurrentValue() - getTotalInvestment();
  }

  int getTotalStocks() {
    return getStocks().length;
  }
}