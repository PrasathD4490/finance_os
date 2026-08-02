import 'package:cloud_firestore/cloud_firestore.dart';

import '../../database/models/stock_model.dart';
import '../../services/firestore_service.dart';

class StockCloudRepository {
  final FirestoreService firestore =
      FirestoreService();

  Future<void> addStock(
    StockModel stock,
  ) async {
    await firestore
        .collection("stocks")
        .add({
      "symbol": stock.symbol,
      "investment": stock.investment,
      "currentValue":
          stock.currentValue,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>
      streamStocks() {
    return firestore
        .collection("stocks")
        .snapshots();
  }
}