import '../database/boxes/stock_box.dart';
import '../database/models/stock_model.dart';

class StockRepository {
  List<StockModel> getStocks() {
    return StockBox.box.values.toList();
  }

  Future<void> addStock(StockModel stock) async {
    await StockBox.box.add(stock);
  }

  Future<void> updateStock(
    int index,
    StockModel stock,
  ) async {
    await StockBox.box.putAt(index, stock);
  }

  Future<void> deleteStock(int index) async {
    await StockBox.box.deleteAt(index);
  }
}