import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/responsive.dart';
import '../providers/auth_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('حساب کاربری')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ContentWidth(
        maxWidth: 520,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  user.displayName.characters.first.toUpperCase(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.displayName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                user.email,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.outline),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Chip(
                label: Text(user.isAdmin ? 'مدیر' : 'کاربر'),
                avatar: Icon(
                  user.isAdmin
                      ? Icons.admin_panel_settings_rounded
                      : Icons.person_rounded,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (user.isAdmin)
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('مدیریت محصولات'),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => context.push(AppRoutes.adminProducts),
              ),
            ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('مدیریت دسته‌بندی‌ها'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.adminCategories),
            ),
            ListTile(
              leading: const Icon(Icons.insights_outlined),
              title: const Text('درآمد فروشگاه'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.adminRevenue),
            ),
            ListTile(
              leading: const Icon(Icons.forum_outlined),
              title: const Text('نظرات کاربران'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.adminReviews),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('تنظیم پیشنهاد ویژه'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.adminOffer),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('سفارش‌های من'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.orders),
            ),
            if (user.isAdmin)
              ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: const Text('مدیریت سفارش‌ها'),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => context.push(AppRoutes.adminOrders),
              ),
            ListTile(
              leading: const Icon(Icons.favorite_border_rounded),
              title: const Text('علاقه‌مندی‌ها'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.favorites),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart_outlined),
              title: const Text('سبد خرید'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => context.push(AppRoutes.cart),
            ),
            const Divider(height: 32),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (context.mounted) context.go(AppRoutes.home);
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('خروج از حساب'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}