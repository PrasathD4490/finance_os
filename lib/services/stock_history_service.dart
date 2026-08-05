import 'package:hive_flutter/hive_flutter.dart';

/// Lightweight stock trade log (no generated Hive adapter).
class StockHistoryService {
  StockHistoryService._();
  static final StockHistoryService instance = StockHistoryService._();

  static const boxName = 'stock_history';

  Box get _box => Hive.box(boxName);

  Future<void> logBuy({
    required String company,
    required String symbol,
    required int quantity,
    required double price,
  }) async {
    await _box.add({
      'type': 'buy',
      'company': company,
      'symbol': symbol,
      'quantity': quantity,
      'price': price,
      'date': DateTime.now().toIso8601String(),
    });
  }

  Future<void> logSell({
    required String company,
    required String symbol,
    required int quantity,
    required double price,
    required double buyPrice,
  }) async {
    final pl = (price - buyPrice) * quantity;
    await _box.add({
      'type': 'sell',
      'company': company,
      'symbol': symbol,
      'quantity': quantity,
      'price': price,
      'buyPrice': buyPrice,
      'profitLoss': pl,
      'date': DateTime.now().toIso8601String(),
    });
  }

  List<Map<String, dynamic>> allNewestFirst() {
    final list = <Map<String, dynamic>>[];
    for (final value in _box.values) {
      if (value is Map) {
        list.add(Map<String, dynamic>.from(value));
      }
    }
    list.sort((a, b) {
      final da = DateTime.tryParse('${a['date']}') ?? DateTime(2000);
      final db = DateTime.tryParse('${b['date']}') ?? DateTime(2000);
      return db.compareTo(da);
    });
    return list;
  }
}
