import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_system/features/auth/presentation/login_screen.dart';
import 'package:inventory_system/features/auth/presentation/register_screen.dart';
import 'package:inventory_system/features/dashboard/presentation/dashboard_screen.dart';
import 'package:inventory_system/features/products/presentation/products_screen.dart';
import 'package:inventory_system/features/products/presentation/product_form_screen.dart';
import 'package:inventory_system/features/products/presentation/product_detail_screen.dart';
import 'package:inventory_system/features/categories/presentation/categories_screen.dart';
import 'package:inventory_system/features/inventory/presentation/stock_movement_screen.dart';
import 'package:inventory_system/features/inventory/presentation/movement_history_screen.dart';
import 'package:inventory_system/features/sharing/presentation/share_preview_screen.dart';
import 'package:inventory_system/features/settings/presentation/settings_screen.dart';
import 'package:inventory_system/core/presentation/shell_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductsScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const ProductFormScreen(),
              ),
              GoRoute(
                path: ':productId',
                builder: (context, state) => ProductDetailScreen(
                  productId: state.pathParameters['productId']!,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => ProductFormScreen(
                      productId: state.pathParameters['productId'],
                    ),
                  ),
                  GoRoute(
                    path: 'stock',
                    builder: (context, state) => StockMovementScreen(
                      productId: state.pathParameters['productId']!,
                    ),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => MovementHistoryScreen(
                      productId: state.pathParameters['productId']!,
                    ),
                  ),
                  GoRoute(
                    path: 'share',
                    builder: (context, state) => SharePreviewScreen(
                      productId: state.pathParameters['productId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
