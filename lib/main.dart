import 'package:inventory_system/features/products/data/catalog_repository.dart';
import 'package:inventory_system/features/products/data/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_system/app/app.dart';

void main({SnapshotStore? storage}) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        if (storage != null) snapshotStore.overrideWithValue(storage),
      ],
      child: const StockFlowApp(),
    ),
  );
}
