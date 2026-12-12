import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../demo.dart';
import 'store.dart';
import 'native_store.dart' if (dart.library.js_interop) 'web_store.dart';

final snapshotStore = Provider<SnapshotStore>((ref) => LocalStore());

class CatalogRepository {
  CatalogRepository(this.storage);
  final SnapshotStore storage;
  Future<List<Item>> load() async {
    final raw = await storage.read();
    if (raw == null) {
      await save(seeds);
      return seeds;
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    if (map['version'] != 1) throw const FormatException('Unknown catalog');
    final items = (map['products'] as List)
        .cast<Map<String, dynamic>>()
        .map(_decode)
        .toList();
    if (items.map((i) => i.id).toSet().length != items.length) {
      throw const FormatException('Duplicate product');
    }
    return items;
  }

  Future<void> save(List<Item> items) => storage.write(
    jsonEncode({'version': 1, 'products': items.map(_encode).toList()}),
  );
  Map<String, Object> _encode(Item item) => {
    'id': item.id,
    'title': item.title,
    'description': item.description,
    'brand': item.brand,
    'category': item.stock.category,
    'quantity': item.stock.count,
    'unit': item.stock.unit.name,
    'photo': switch (item.photo) {
      Sample(:final index) => index,
      Upload(:final data) => base64Encode(data),
    },
  };
  Item _decode(Map<String, dynamic> map) {
    final photo = switch (map['photo']) {
      int i when i >= 0 && i < seeds.length => Sample(i),
      String data when data.isNotEmpty => Upload(base64Decode(data)),
      _ => throw const FormatException('Invalid photo'),
    };
    final count = map['quantity'] as int;
    if (count < 0) throw const FormatException('Negative quantity');
    return Item(
      map['id'] as int,
      map['title'] as String,
      map['description'] as String,
      map['brand'] as String,
      photo,
      (
        category: map['category'] as String,
        count: count,
        unit: Measure.values.byName(map['unit'] as String),
      ),
    );
  }
}

class Catalog extends AsyncNotifier<List<Item>> {
  late CatalogRepository repository;
  bool _writing = false;
  @override
  Future<List<Item>> build() {
    repository = CatalogRepository(ref.watch(snapshotStore));
    return repository.load();
  }

  Future<void> _commit(List<Item> next) async {
    if (_writing) throw StateError('Save in progress');
    _writing = true;
    try {
      await repository.save(next);
      state = AsyncData(next);
    } finally {
      _writing = false;
    }
  }

  Future<void> save(Item item) =>
      _commit([item, ...state.requireValue.where((e) => e.id != item.id)]);
  Future<void> reset() => _commit(seeds);
}

final catalog = AsyncNotifierProvider<Catalog, List<Item>>(Catalog.new);
