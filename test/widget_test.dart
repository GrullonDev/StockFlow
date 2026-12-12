import 'package:inventory_system/features/products/data/catalog_repository.dart';

import 'memory_store.dart';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inventory_system/app/app.dart';
import 'package:inventory_system/features/products/demo.dart';
import 'package:inventory_system/features/products/presentation/product_form_screen.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';

void main() {
  test('only fixtures suggest visible units', () {
    expect(Fixtures().lookup(Upload(Uint8List(1))), isNull);
    expect(Fixtures().lookup(const Sample(1)), (
      category: 'Regalos',
      count: 1,
      unit: Measure.box,
    ));
  });
  testWidgets('unknown photo stays manual', (t) async {
    final item = Item(
      9,
      'A',
      'B',
      'C',
      Upload(
        (await rootBundle.load('assets/images/0.png')).buffer.asUint8List(),
      ),
      (count: 7, category: 'D', unit: Measure.pack),
    );
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            GlobalCupertinoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          home: ProductFormScreen(item: item),
        ),
      ),
    );
    await t.tap(find.text('Sugerir desde una foto (demo)'));
    await t.pump();
    expect(find.textContaining('No analizamos'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });
  testWidgets('create, correct suggestion, edit, cancel and preview', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    Future<void> press(String s) => tap(find.text(s));
    await t.pumpWidget(
      ProviderScope(
        overrides: [snapshotStore.overrideWithValue(MemoryStore())],
        child: const StockFlowApp(),
      ),
    );
    await t.pumpAndSettle();
    await press('Entrar a la demo');
    await press('Regalos');
    expect(find.text('Tazas Terracota'), findsNothing);
    await press('Todas');
    await press('Nuevo producto');
    await press('Guardar');
    expect(find.text('Campo obligatorio'), findsWidgets);
    await tap(find.byType(OutlinedButton));
    const suggest = 'Sugerir desde una foto (demo)';
    await press(suggest);
    expect(find.text('2'), findsOneWidget);
    await t.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .last,
      '37',
    );
    await press('Aplicar al formulario');
    final fields = find.byType(TextFormField);
    for (final entry in ['Luna', 'Hecho a mano', 'Taller'].asMap().entries) {
      await t.enterText(fields.at(entry.key), entry.value);
    }
    await press('Guardar');
    expect(find.textContaining('37'), findsOneWidget);
    await press('Editar');
    await press(suggest);
    await tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancelar'),
      ),
    );
    expect(find.text('37'), findsOneWidget);
    await press(suggest);
    await press('Aplicar al formulario');
    await tap(find.byType(BackButton));
    await tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancelar'),
      ),
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('2'), findsOneWidget);
    await press('Cancelar');
    await press('Descartar');
    expect(find.textContaining('37'), findsOneWidget);
    await press('Editar');
    await t.enterText(fields.first, 'Sol');
    await press('Guardar');
    await press('Compartir');
    expect(find.text('Sol'), findsOneWidget);
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text,
      'Sol\nHecho a mano\nTaller · Cocina',
    );
    expect(find.textContaining('37'), findsNothing);
    await tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press('Ajustes');
    await press('Reiniciar demo y borrar cambios');
    await press('Cancelar');
    await press('Reiniciar demo y borrar cambios');
    await press('Restaurar ejemplos');
    await press('Entrar a la demo');
    expect(find.text('Sol'), findsNothing);
  });
}
