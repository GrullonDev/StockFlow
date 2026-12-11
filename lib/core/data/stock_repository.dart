import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventory_system/core/domain/stock_movement.dart';

abstract interface class StockRepository {
  Stream<List<StockMovement>> watchMovements(
    String businessId,
    String productId,
  );
  Stream<List<StockMovement>> watchAllMovements(String businessId);
}

class FirestoreStockRepository implements StockRepository {
  FirestoreStockRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String businessId) =>
      _firestore.collection('businesses/$businessId/movements');

  @override
  Stream<List<StockMovement>> watchMovements(
    String businessId,
    String productId,
  ) => _col(businessId)
      .where('productId', isEqualTo: productId)
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map(
        (s) => s.docs
            .map((d) => StockMovement.fromJson({...d.data(), 'id': d.id}))
            .toList(),
      );

  @override
  Stream<List<StockMovement>> watchAllMovements(String businessId) =>
      _col(businessId)
          .orderBy('timestamp', descending: true)
          .limit(100)
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => StockMovement.fromJson({...d.data(), 'id': d.id}))
                .toList(),
          );
}
