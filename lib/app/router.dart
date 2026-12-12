import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/presentation/shell_screen.dart';
import '../features/products/presentation/products_screen.dart';
import '../features/products/presentation/product_form_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/sharing/presentation/share_preview_screen.dart';
import '../features/products/demo.dart';

final routerProvider = Provider((ref) {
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
        builder: (_, _) => const ProductFormScreen(),
      ),
      for (final action in ['edit', 'share'])
        GoRoute(
          path: '/products/:id/$action',
          builder: (_, s) {
            final item = ref
                .read(catalog)
                .where((p) => p.id.toString() == s.pathParameters['id'])
                .firstOrNull;
            if (item == null) return const LoginScreen();
            return action == 'edit'
                ? ProductFormScreen(item: item)
                : SharePreviewScreen(item: item);
          },
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
