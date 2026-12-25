import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/admin/presentation/pages/admin_product_form_page.dart';
import '../../features/admin/presentation/pages/admin_products_page.dart';
import '../../features/admin/presentation/pages/admin_revenue_page.dart';
import '../../features/reviews/presentation/pages/admin_reviews_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/categories/presentation/pages/admin_categories_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/offers/presentation/pages/admin_offer_page.dart';
import '../../features/orders/presentation/pages/admin_orders_page.dart';
import '../../features/orders/presentation/pages/checkout_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import '../../features/shell/presentation/pages/main_shell.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const products = '/products';
  static const cart = '/cart';
  static const favorites = '/favorites';
  static const login = '/login';
  static const register = '/register';
  static const profile = '/profile';
  static const checkout = '/checkout';
  static const orders = '/orders';
  static const adminProducts = '/admin/products';
  static const adminProductNew = '/admin/products/new';
  static const adminOrders = '/admin/orders';
  static const adminCategories = '/admin/categories';
  static const adminOffer = '/admin/offer';
  static const adminRevenue = '/admin/revenue';
  static const adminReviews = '/admin/reviews';
  static String productDetails(int id) => '/product/$id';
  static String adminProductEdit(int id) => '/admin/products/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authStateProvider, (_, __) => refresh.value++);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(currentUserProvider);
      final loading = ref.read(authStateProvider).isLoading;
      final path = state.matchedLocation;
      final needsLogin = path == AppRoutes.profile ||
          path == AppRoutes.checkout ||
          path == AppRoutes.orders;

      if (user == null && needsLogin && !loading) return AppRoutes.login;

      final hasSession = Supabase.instance.client.auth.currentSession != null;
      if (hasSession && path == AppRoutes.login) return AppRoutes.home;

      if (path.startsWith('/admin')) {
        if (loading) return null;
        if (user == null || !user.isAdmin) return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const MainShell(),
      ),
      GoRoute(
        path: AppRoutes.products,
        builder: (context, state) => const ProductsPage(),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) return const _NotFoundPage();
          return ProductDetailsPage(productId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutPage(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrdersPage(),
      ),
      GoRoute(
        path: AppRoutes.adminOrders,
        builder: (context, state) => const AdminOrdersPage(),
      ),
      GoRoute(
        path: AppRoutes.adminCategories,
        builder: (context, state) => const AdminCategoriesPage(),
      ),
      GoRoute(
        path: AppRoutes.adminOffer,
        builder: (context, state) => const AdminOfferPage(),
      ),
      GoRoute(
        path: AppRoutes.adminProducts,
        builder: (context, state) => const AdminProductsPage(),
      ),
      GoRoute(
        path: AppRoutes.adminProductNew,
        builder: (context, state) => const AdminProductFormPage(),
      ),
      GoRoute(
        path: AppRoutes.adminRevenue,
        builder: (context, state) => const AdminRevenuePage(),
      ),
      GoRoute(
        path: AppRoutes.adminReviews,
        builder: (context, state) => const AdminReviewsPage(),
      ),
      GoRoute(
        path: '/admin/products/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) return const _NotFoundPage();
          return AdminProductFormPage(productId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundPage(),
  );
});

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, size: 56),
            const SizedBox(height: 16),
            const Text('صفحه‌ی مورد نظر پیدا نشد.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('بازگشت به صفحه‌ی اصلی'),
            ),
          ],
        ),
      ),
    );
  }
}