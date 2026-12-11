import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_system/core/data/auth_repository.dart';
import 'package:inventory_system/core/data/product_repository.dart';
import 'package:inventory_system/core/data/category_repository.dart';
import 'package:inventory_system/core/data/stock_repository.dart';
import 'package:inventory_system/core/data/storage_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (_) => FirebaseAuth.instance,
);
final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);
final firebaseStorageProvider = Provider<FirebaseStorage>(
  (_) => FirebaseStorage.instance,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(ref.watch(firebaseAuthProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => FirestoreProductRepository(ref.watch(firestoreProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => FirestoreCategoryRepository(ref.watch(firestoreProvider)),
);

final stockRepositoryProvider = Provider<StockRepository>(
  (ref) => FirestoreStockRepository(ref.watch(firestoreProvider)),
);

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => FirebaseStorageRepository(ref.watch(firebaseStorageProvider)),
);
