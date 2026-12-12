abstract interface class SnapshotStore {
  Future<String?> read();
  Future<void> write(String value);
}
