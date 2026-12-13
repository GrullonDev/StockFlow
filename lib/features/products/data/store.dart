abstract interface class SnapshotStore {
  Future<String?> read();
  Future<void> write(String value);
}

class StaleCatalog implements Exception {
  const StaleCatalog();
}
