import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/presentation/shell_screen.dart';
import '../features/products/presentation/products_screen.dart';
import '../features/products/presentation/product_form_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/sharing/presentation/share_preview_screen.dart';

import 'package:inventory_system/features/products/data/catalog_repository.dart';

final routerProvider = Provider((ref) {
  final createKey = GlobalKey<ProductFormState>();
  final editKey = GlobalKey<ProductFormState>();
  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (_, _, child) => ShellScreen(child: child),
        routes: [
          for (final name in [
            'dashboard',
            'products',
            'categories',
            'settings',
          ])
            GoRoute(
              path: '/$name',
              builder: (_, s) => ProductsScreen(
                key: ValueKey(s.uri),
                page: name,
                category: s.uri.queryParameters['category'],
              ),
            ),
        ],
      ),
      GoRoute(
        path: '/products/new',
        onExit: (_, _) => createKey.currentState?.allowExit() ?? true,
        builder: (_, _) => ProductFormScreen(key: createKey),
      ),
      for (final action in ['edit', 'share'])
        GoRoute(
          path: '/products/:id/$action',
          onExit: action == 'edit'
              ? (_, _) => editKey.currentState?.allowExit() ?? true
              : null,
          builder: (_, s) {
            final item = ref
                .read(catalog)
                .requireValue
                .where((p) => p.id.toString() == s.pathParameters['id'])
                .firstOrNull;
            if (item == null) return const LoginScreen();
            return action == 'edit'
                ? ProductFormScreen(key: editKey, item: item)
                : SharePreviewScreen(item: item);
          },
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
