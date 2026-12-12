import 'package:inventory_system/features/products/data/catalog_repository.dart';
import 'package:inventory_system/features/products/presentation/confirm.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_system/app/router.dart';
import 'package:inventory_system/app/theme.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';

class StockFlowApp extends StatelessWidget {
  const StockFlowApp({super.key, this.locale = const Locale('es')});

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final data = ref.watch(catalog);
        if (!data.hasValue) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: delegates,
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) {
                    final l = AppLocalizations.of(context)!;
                    return data.hasError
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l.loadFailed),
                                TextButton(
                                  onPressed: () => ref.invalidate(catalog),
                                  child: Text(l.retryLoad),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    if (!await confirm(
                                          context,
                                          l.resetQuestion,
                                          l.resetNow,
                                        ) ||
                                        !context.mounted) {
                                      return;
                                    }
                                    try {
                                      await ref.read(catalog.notifier).reset();
                                    } catch (e) {
                                      if (context.mounted) {
                                        feedbackMessage(
                                          context,
                                          saveError(l, e),
                                        );
                                      }
                                    }
                                  },
                                  child: Text(l.resetDemo),
                                ),
                              ],
                            ),
                          )
                        : const CircularProgressIndicator();
                  },
                ),
              ),
            ),
          );
        }
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
          title: 'StockFlow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          localizationsDelegates: delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          routerConfig: router,
        );
      },
    );
  }

  static const delegates = [
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    ...AppLocalizations.localizationsDelegates,
  ];
}
