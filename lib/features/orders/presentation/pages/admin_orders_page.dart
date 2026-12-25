import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/orders_providers.dart';
import '../widgets/order_tile.dart';

class AdminOrdersPage extends ConsumerWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('مدیریت سفارش‌ها')),
        body: const Center(child: Text('دسترسی به این بخش مجاز نیست.')),
      );
    }

    final ordersAsync = ref.watch(allOrdersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت سفارش‌ها')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(e is AppFailure ? e.message : 'مشکلی پیش آمد.'),
        ),
        data: (orders) => orders.isEmpty
            ? const Center(child: Text('سفارشی ثبت نشده است.'))
            : RefreshIndicator(
          onRefresh: () => ref.refresh(allOrdersProvider.future),
          child: ContentWidth(
            maxWidth: 900,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final order = orders[i];
                return OrderTile(
                  order: order,
                  showCustomer: true,
                  onStatusChanged: (status) async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await ref
                          .read(ordersRepositoryProvider)
                          .updateStatus(order.id, status);
                      ref.invalidate(allOrdersProvider);
                    } on AppFailure catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}