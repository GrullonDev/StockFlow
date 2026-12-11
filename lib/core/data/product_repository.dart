import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventory_system/core/domain/product.dart';

abstract interface class ProductRepository {
  Stream<List<Product>> watchProducts(String businessId);
  Future<Product?> getProduct(String businessId, String productId);
  Future<void> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> archiveProduct(String businessId, String productId);
  Stream<List<Product>> searchProducts(String businessId, String query);
}

class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String businessId) =>
      _firestore.collection('businesses/$businessId/products');

  @override
  Stream<List<Product>> watchProducts(String businessId) => _col(businessId)
      .where('active', isEqualTo: true)
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map(
        (s) => s.docs
            .map((d) => Product.fromJson({...d.data(), 'id': d.id}))
            .toList(),
      );

  @override
  Future<Product?> getProduct(String businessId, String productId) async {
    final doc = await _col(businessId).doc(productId).get();
    if (!doc.exists) return null;
    return Product.fromJson({...doc.data()!, 'id': doc.id});
  }

  @override
  Future<void> createProduct(Product product) =>
      _col(product.businessId)
          .doc(product.id)
          .set(product.toJson()..remove('id'));

  @override
  Future<void> updateProduct(Product product) =>
      _col(product.businessId)
          .doc(product.id)
          .update(product.toJson()..remove('id'));

  @override
  Future<void> archiveProduct(String businessId, String productId) =>
      _col(businessId)
          .doc(productId)
          .update({'active': false, 'updatedAt': FieldValue.serverTimestamp()});

  @override
  Stream<List<Product>> searchProducts(String businessId, String query) =>
      watchProducts(businessId).map(
        (products) => products
            .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
            .toList(),
      );
}
