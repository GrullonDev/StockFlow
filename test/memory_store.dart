import 'package:inventory_system/features/products/data/store.dart';

class MemoryStore implements SnapshotStore {
  String? value;
  bool fail = false;
  int writes = 0;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String data) async {
    if (fail) throw StateError('Quota exceeded');
    writes++;
    value = data;
  }
}
