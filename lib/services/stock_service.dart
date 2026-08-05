import '../database/models/stock_model.dart';
import '../repositories/cloud/stock_cloud_repository.dart';
import '../repositories/stock_repository.dart';
import 'stock_history_service.dart';

class StockService {
  final StockRepository _local = StockRepository();
  final StockCloudRepository _cloud = StockCloudRepository();
  final _history = StockHistoryService.instance;

  List<StockModel> getStocks() => _local.getStocks();

  Future<void> addStock(StockModel stock) async {
    await _local.addStock(stock);
    await _history.logBuy(
      company: stock.company,
      symbol: stock.symbol,
      quantity: stock.quantity,
      price: stock.buyPrice,
    );
    try {
      await _cloud.addStock(stock);
    } catch (_) {}
  }

  Future<void> updateStock(int index, StockModel stock) async {
    await _local.updateStock(index, stock);
  }

  Future<void> deleteStock(int index) async {
    await _local.deleteStock(index);
  }

  Future<void> sellStock({
    required int index,
    required StockModel stock,
    required int sellQty,
    required double sellPrice,
  }) async {
    if (sellQty <= 0 || sellQty > stock.quantity) {
      throw Exception('Enter a valid sell quantity.');
    }
    if (sellPrice <= 0) {
      throw Exception('Enter a valid sell price.');
    }

    await _history.logSell(
      company: stock.company,
      symbol: stock.symbol,
      quantity: sellQty,
      price: sellPrice,
      buyPrice: stock.buyPrice,
    );

    final left = stock.quantity - sellQty;
    if (left == 0) {
      await _local.deleteStock(index);
    } else {
      await _local.updateStock(
        index,
        StockModel(
          company: stock.company,
          symbol: stock.symbol,
          quantity: left,
          buyPrice: stock.buyPrice,
          currentPrice: sellPrice,
        ),
      );
    }
  }
}
