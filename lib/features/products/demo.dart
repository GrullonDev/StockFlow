import 'dart:typed_data';

import 'stock.dart';
export 'stock.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

sealed class Photo {
  const Photo();
  ImageProvider get image;
}

class Sample extends Photo {
  const Sample(this.index);
  final int index;
  @override
  ImageProvider get image => AssetImage('assets/images/$index.png');
}

class Upload extends Photo {
  Upload(this.data);
  final Uint8List data;
  @override
  ImageProvider get image => MemoryImage(data);
}

typedef Suggestion = ({int count, String category, Measure unit});

abstract interface class Suggestions {
  Suggestion? lookup(Photo photo);
}

class Fixtures implements Suggestions {
  @override
  Suggestion? lookup(Photo photo) => switch (photo) {
    Sample(index: 0) => (count: 2, category: 'Cocina', unit: Measure.piece),
    Sample(index: 1) => (count: 1, category: 'Regalos', unit: Measure.box),
    Sample(index: 2) => (count: 3, category: 'Decoración', unit: Measure.piece),
    _ => null,
  };
}

final suggestions = Provider<Suggestions>((_) => Fixtures());

class Item {
  const Item(
    this.id,
    this.title,
    this.description,
    this.brand,
    this.photo,
    this.stock, {
    this.history = const [],
  });
  final int id;
  final String title, description, brand;
  final Photo photo;
  final Suggestion stock;
  final List<Movement> history;
  Item withHistory(List<Movement> entries, {int? count}) => Item(
    id,
    title,
    description,
    brand,
    photo,
    (category: stock.category, unit: stock.unit, count: count ?? stock.count),
    history: entries,
  );

  String get caption => '$title\n$description\n$brand · ${stock.category}';
}

const seeds = [
  Item(
    0,
    'Tazas Terracota',
    'Cerámica esmaltada para tu café de la mañana.',
    'Casa Nube',
    Sample(0),
    (count: 12, category: 'Cocina', unit: Measure.piece),
  ),
  Item(
    1,
    'Caja Salvia',
    'Un detalle en verde con lazo de algodón.',
    'Lino',
    Sample(1),
    (count: 6, category: 'Regalos', unit: Measure.box),
  ),
  Item(
    2,
    'Floreros Cobalto',
    'Vidrio azul para dar color a tu mesa.',
    'Casa Nube',
    Sample(2),
    (count: 9, category: 'Decoración', unit: Measure.piece),
  ),
];
