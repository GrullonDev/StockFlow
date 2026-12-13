import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_system/features/products/data/catalog_repository.dart';
import 'package:inventory_system/features/products/demo.dart';
import 'package:inventory_system/app/app.dart';
import 'package:material_ui/material_ui.dart';

import 'memory_store.dart';

void main() {
  testWidgets('recovery replaces damaged data only after explicit reset', (
    t,
  ) async {
    final store = MemoryStore()..value = '{';
    await t.pumpWidget(
      ProviderScope(
        overrides: [snapshotStore.overrideWithValue(store)],
        child: const StockFlowApp(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Volver a intentar'), findsOneWidget);
    await t.tap(find.text('Reiniciar demo y borrar cambios'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    expect(store.writes, 0);
    await t.tap(find.text('Reiniciar demo y borrar cambios'));
    await t.pumpAndSettle();
    await t.tap(find.text('Restaurar ejemplos'));
    await t.pumpAndSettle();
    expect(find.text('Entrar a la demo'), findsOneWidget);
    expect(store.writes, 1);
  });

  test(
    'changes and history commit together and reset survives restart',
    () async {
      final store = MemoryStore();
      final c = ProviderContainer(
        overrides: [snapshotStore.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      await c.read(catalog.future);
      final service = c.read(catalog.notifier);
      await service.adjust(1, ActionType.incoming, 3, 'Llegaron');
      await service.adjust(1, ActionType.outgoing, 2, 'Muestra');
      await service.adjust(1, ActionType.recount, 0, 'Inventario');
      final persisted = store.value;
      await expectLater(
        service.adjust(1, ActionType.outgoing, 1, 'Rechazo'),
        throwsA(isA<InvalidMovement>()),
      );
      await expectLater(
        service.adjust(1, ActionType.incoming, 1, ' '),
        throwsA(isA<InvalidMovement>()),
      );
      store.fail = true;
      await expectLater(
        service.adjust(1, ActionType.incoming, 4, 'Error'),
        throwsStateError,
      );
      expect(store.value, persisted);
      expect(c.read(catalog).requireValue.first.stock.count, 0);
      final restored = (await CatalogRepository(store).load()).first;
      expect(restored.history.map((m) => (m.before, m.after)), [
        (7, 0),
        (9, 7),
        (6, 9),
      ]);
      expect(restored.history.first.reason, 'Inventario');
      expect(restored.history.first.unit, Measure.box);
      expect(restored.history.first.timestamp.isUtc, isTrue);
      store.fail = false;
      await service.reset();
      expect(
        (await CatalogRepository(
          store,
        ).load()).every((item) => item.history.isEmpty),
        isTrue,
      );
    },
  );
  test('existing v1 product edit logs a recount and preserves previous unit', () async {
    final store = MemoryStore()
      ..value =
          '{"version":1,"products":[{"id":10,"title":"A","description":"B","category":"C","brand":"D","quantity":9,"unit":"box","photo":"AQI="}]}';
    final c = ProviderContainer(
      overrides: [snapshotStore.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    final old = (await c.read(catalog.future)).single;
    expect((old.photo as Upload).data, [1, 2]);
    await c
        .read(catalog.notifier)
        .save(
          Item(old.id, 'Nuevo', 'B', 'D', old.photo, (
            count: 3,
            unit: Measure.pack,
            category: 'C',
          )),
          editReason: 'Edición',
        );
    final entry = (await CatalogRepository(store).load()).single.history.single;
    expect(
      (entry.type, entry.before, entry.after, entry.previousUnit, entry.unit),
      (ActionType.recount, 9, 3, Measure.box, Measure.pack),
    );
  });
  testWidgets('cancel, prevent negative and confirm stock on a phone layout', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(320, 850));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final store = MemoryStore();
    await t.pumpWidget(
      ProviderScope(
        overrides: [snapshotStore.overrideWithValue(store)],
        child: const StockFlowApp(),
      ),
    );
    await t.pumpAndSettle();
    Future<void> press(String title) async {
      final target = find.text(title).first;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await press('Entrar a la demo');
    await press('Stock');
    await press('Cancelar');
    expect(store.writes, 1);
    await press('Stock');
    await press('Salida');
    final fields = find.byType(TextFormField);
    await t.enterText(fields.first, '13');
    await t.enterText(fields.last, 'Venta local');
    await press('Confirmar cambio');
    expect(find.text('Stock insuficiente'), findsOneWidget);
    expect(store.writes, 1);
    await t.enterText(fields.first, '3');
    await press('Confirmar cambio');
    expect(store.writes, 2);
    await press('Inicio');
    expect(find.textContaining('12 piezas → 9 piezas'), findsOneWidget);
    expect(find.textContaining('Venta local'), findsOneWidget);
  });
}
