import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';

import '../database/boxes/stock_box.dart';
import '../database/models/stock_model.dart';
import 'stock_service.dart';

/// Live quotes via Yahoo Finance chart API (no API key).
/// Indian symbols: use RELIANCE.NS / TCS.NS / INFY.BO etc.
class StockPriceService {
  StockPriceService._();
  static final StockPriceService instance = StockPriceService._();

  static const _lastRefreshKey = 'stocks_last_price_refresh';

  final StockService _stocks = StockService();

  DateTime? get lastRefreshAt {
    if (!Hive.isBoxOpen('theme')) return null;
    final raw = Hive.box('theme').get(_lastRefreshKey);
    if (raw is! String) return null;
    return DateTime.tryParse(raw);
  }

  bool get shouldAutoRefreshDaily {
    final last = lastRefreshAt;
    if (last == null) return true;
    final now = DateTime.now();
    return last.year != now.year ||
        last.month != now.month ||
        last.day != now.day;
  }

  /// Normalize symbol for Yahoo (defaults to NSE `.NS` when no exchange suffix).
  String normalizeSymbol(String raw) {
    var s = raw.trim().toUpperCase();
    if (s.isEmpty) return s;
    if (s.contains('.')) return s;
    // Common US tickers left bare; Indian tickers usually need exchange.
    // Prefer NSE for this app's ₹ portfolio.
    return '$s.NS';
  }

  Future<double?> fetchPrice(String symbol) async {
    final candidates = <String>[];
    final trimmed = symbol.trim().toUpperCase();
    if (trimmed.isEmpty) return null;

    if (trimmed.contains('.')) {
      candidates.add(trimmed);
    } else {
      candidates.addAll(['$trimmed.NS', '$trimmed.BO', trimmed]);
    }

    for (final sym in candidates) {
      final price = await _fetchYahoo(sym);
      if (price != null && price > 0) return price;
    }
    return null;
  }

  Future<double?> _fetchYahoo(String symbol) async {
    final uri = Uri.parse(
      'https://query1.finance.yahoo.com/v8/finance/chart/'
      '${Uri.encodeComponent(symbol)}'
      '?interval=1d&range=5d',
    );

    try {
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'Mozilla/5.0 (FinanceOS)',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final chart = data['chart'] as Map<String, dynamic>?;
      final result = chart?['result'];
      if (result is! List || result.isEmpty) return null;

      final first = result.first as Map<String, dynamic>;
      final meta = first['meta'] as Map<String, dynamic>?;
      final regular = meta?['regularMarketPrice'];
      if (regular is num) return regular.toDouble();

      final indicators = first['indicators'] as Map<String, dynamic>?;
      final quote = indicators?['quote'];
      if (quote is List && quote.isNotEmpty) {
        final closes = (quote.first as Map<String, dynamic>)['close'];
        if (closes is List) {
          for (var i = closes.length - 1; i >= 0; i--) {
            final c = closes[i];
            if (c is num) return c.toDouble();
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Refresh all holdings. Returns how many prices updated.
  Future<PriceRefreshResult> refreshAllPrices() async {
    final box = StockBox.box;
    if (box.isEmpty) {
      return const PriceRefreshResult(updated: 0, failed: 0, message: 'No stocks to refresh.');
    }

    var updated = 0;
    var failed = 0;
    final failures = <String>[];

    for (var i = 0; i < box.length; i++) {
      final stock = box.getAt(i);
      if (stock is! StockModel) continue;

      final price = await fetchPrice(stock.symbol);
      if (price == null) {
        failed++;
        failures.add(stock.symbol);
        continue;
      }

      await _stocks.updateStock(
        i,
        StockModel(
          company: stock.company,
          symbol: stock.symbol,
          quantity: stock.quantity,
          buyPrice: stock.buyPrice,
          currentPrice: price,
        ),
      );
      updated++;
    }

    if (Hive.isBoxOpen('theme')) {
      await Hive.box('theme').put(
        _lastRefreshKey,
        DateTime.now().toIso8601String(),
      );
    }

    final msg = failed == 0
        ? 'Updated $updated price${updated == 1 ? '' : 's'}.'
        : 'Updated $updated · failed $failed'
            '${failures.isEmpty ? '' : ' (${failures.take(3).join(', ')})'}. '
            'Tip: use symbols like RELIANCE.NS or TCS.NS';

    return PriceRefreshResult(
      updated: updated,
      failed: failed,
      message: msg,
    );
  }
}

class PriceRefreshResult {
  final int updated;
  final int failed;
  final String message;

  const PriceRefreshResult({
    required this.updated,
    required this.failed,
    required this.message,
  });
}
