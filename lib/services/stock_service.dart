import '../database/models/stock_model.dart';
import '../repositories/stock_repository.dart';
import '../repositories/cloud/stock_cloud_repository.dart';

class StockService {
  final StockRepository _local = StockRepository();
  final StockCloudRepository _cloud = StockCloudRepository();

  List<StockModel> getStocks() {
    return _local.getStocks();
  }

  Future<void> addStock(StockModel stock) async {
    await _local.addStock(stock);

    try {
      await _cloud.addStock(stock);
    } catch (_) {}
  }

  Future<void> updateStock(
    int index,
    StockModel stock,
  ) async {
    await _local.updateStock(index, stock);
  }

  Future<void> deleteStock(int index) async {
    await _local.deleteStock(index);
  }
}