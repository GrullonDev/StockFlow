import 'package:inventory_system/features/products/data/catalog_repository.dart';

import 'memory_store.dart';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_system/app/app.dart';
import 'package:inventory_system/main.dart' as app;
import 'package:material_ui/material_ui.dart';

void main() {
  for (final language in ['es', 'en']) {
    testWidgets('Startup and catalog with $language package delegates', (
      tester,
    ) async {
      final spanish = language == 'es';
      if (spanish) {
        tester.platformDispatcher.localeTestValue = const Locale('es', 'GT');
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        app.main(storage: MemoryStore());
      } else {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [snapshotStore.overrideWithValue(MemoryStore())],
            child: const StockFlowApp(locale: Locale('en')),
          ),
        );
      }
      await tester.pumpAndSettle();
      final entry = find.text(spanish ? 'Entrar a la demo' : 'Enter demo');
      final context = tester.element(entry);
      expect(Localizations.localeOf(context).languageCode, language);
      expect(
        MaterialLocalizations.of(context).cancelButtonLabel,
        spanish ? 'Cancelar' : 'Cancel',
      );
      expect(
        CupertinoLocalizations.of(context).copyButtonLabel,
        spanish ? 'Copiar' : 'Copy',
      );
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(
        find.text(spanish ? 'Nuevo producto' : 'New product'),
        findsOneWidget,
      );
      expect(find.text('Tazas Terracota'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
