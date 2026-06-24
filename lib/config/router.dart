import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers/auth_provider.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/subscription_locked_screen.dart';
import '../features/developer_dashboard/developer_dashboard_screen.dart';
import '../features/developer_dashboard/developer_login_screen.dart';
import '../features/debts/debts_screen.dart';
import '../features/home/home_screen.dart';
import '../features/invoices/invoices_screen.dart';
import '../features/products/add_edit_product_screen.dart';
import '../features/products/checkout_screen.dart';
import '../features/products/products_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';

class AppRouter {
  static GoRouter build(WidgetRef ref) {
    return GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: '/auth',
          builder: (_, __) => const AuthScreen(),
        ),
        GoRoute(
          path: '/subscription-locked',
          builder: (_, __) => const SubscriptionLockedScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, __) => const HomeScreen(),
        ),
        GoRoute(
          path: '/products',
          builder: (_, __) => const ProductsScreen(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (_, state) => AddEditProductScreen(
                prefilledBarcode: state.uri.queryParameters['barcode'],
              ),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (_, state) =>
                  AddEditProductScreen(productId: state.pathParameters['id']),
            ),
          ],
        ),
        GoRoute(
          path: '/checkout',
          builder: (_, __) => const CheckoutScreen(),
        ),
        GoRoute(
          path: '/invoices',
          builder: (_, __) => const InvoicesScreen(),
        ),
        GoRoute(
          path: '/debts',
          builder: (_, __) => const DebtsScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/developer-login',
          builder: (_, __) => const DeveloperLoginScreen(),
        ),
        GoRoute(
          path: '/developer-dashboard',
          builder: (_, __) => const DeveloperDashboardScreen(),
        ),
      ],
      redirect: (context, state) {
        // Add any global auth redirects here
        return null;
      },
    );
  }
}