import 'dart:typed_data';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_system/features/products/data/catalog_repository.dart';
import 'package:inventory_system/features/products/data/native_store.dart';
import 'package:inventory_system/features/products/demo.dart';

import 'memory_store.dart';

void main() {
  final photo = Uint8List.fromList([0, 1, 255, 95]);
  final custom = Item(12, 'Demo', 'Objeto', 'Marca', Upload(photo), (
    category: 'Arte',
    count: 4,
    unit: Measure.pack,
  ));
  test(
    'native file reload retains uploaded bytes, edited items and reset',
    () async {
      final dir = await Directory.systemTemp.createTemp('stockflow');
      addTearDown(() => dir.delete(recursive: true));
      CatalogRepository restart() =>
          CatalogRepository(LocalStore(directory: () async => dir));
      expect(await restart().load(), seeds);
      await restart().save([custom]);
      final item = (await restart().load()).single;
      expect(item.title, custom.title);
      expect((item.photo as Upload).data, photo);
      expect(item.stock, custom.stock);
      await restart().save([]);
      expect(await restart().load(), isEmpty);
    },
  );
  test(
    'failed writes leave state untouched and reset persists only fixtures',
    () async {
      final storage = MemoryStore();
      final container = ProviderContainer(
        overrides: [snapshotStore.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);
      await container.read(catalog.future);
      final repo = container.read(catalog.notifier);
      storage.fail = true;
      await expectLater(repo.save(custom), throwsStateError);
      expect(container.read(catalog).requireValue, seeds);
      storage.fail = false;
      await repo.save(custom);
      await repo.reset();
      final restored = await CatalogRepository(storage).load();
      expect(restored.map((i) => i.title), seeds.map((i) => i.title));
      expect(storage.writes, 3);
    },
  );
  test('damaged snapshot is not replaced by seeds', () async {
    final storage = MemoryStore()..value = '{';
    await expectLater(CatalogRepository(storage).load(), throwsFormatException);
    expect(storage.writes, 0);
  });
}
