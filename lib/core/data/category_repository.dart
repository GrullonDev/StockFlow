import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventory_system/core/domain/category.dart';

abstract interface class CategoryRepository {
  Stream<List<Category>> watchCategories(String businessId);
  Future<void> createCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String businessId, String categoryId);
}

class FirestoreCategoryRepository implements CategoryRepository {
  FirestoreCategoryRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String businessId) =>
      _firestore.collection('businesses/$businessId/categories');

  @override
  Stream<List<Category>> watchCategories(String businessId) => _col(businessId)
      .where('active', isEqualTo: true)
      .orderBy('name')
      .snapshots()
      .map(
        (s) => s.docs
            .map((d) => Category.fromJson({...d.data(), 'id': d.id}))
            .toList(),
      );

  @override
  Future<void> createCategory(Category category) =>
      _col(category.businessId)
          .doc(category.id)
          .set(category.toJson()..remove('id'));

  @override
  Future<void> updateCategory(Category category) =>
      _col(category.businessId)
          .doc(category.id)
          .update(category.toJson()..remove('id'));

  @override
  Future<void> deleteCategory(String businessId, String categoryId) =>
      _col(businessId).doc(categoryId).update({'active': false});
}
