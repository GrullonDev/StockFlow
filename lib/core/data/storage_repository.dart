import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

abstract interface class StorageRepository {
  Future<String> uploadProductPhoto({
    required String businessId,
    required String productId,
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  });
  Future<void> deletePhoto(String path);
}

class FirebaseStorageRepository implements StorageRepository {
  FirebaseStorageRepository(this._storage);
  final FirebaseStorage _storage;

  @override
  Future<String> uploadProductPhoto({
    required String businessId,
    required String productId,
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final ref = _storage.ref(
      'businesses/$businessId/products/$productId/$fileName',
    );
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  @override
  Future<void> deletePhoto(String path) => _storage.ref(path).delete();
}
