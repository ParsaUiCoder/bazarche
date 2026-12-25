import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/revenue_providers.dart';

class AdminRevenuePage extends ConsumerWidget {
  const AdminRevenuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('درآمد')),
        body: const Center(child: Text('دسترسی به این بخش مجاز نیست.')),
      );
    }

    final async = ref.watch(revenueProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('درآمد فروشگاه')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e is AppFailure ? e.message : 'مشکلی پیش آمد.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(revenueProvider),
                child: const Text('تلاش مجدد'),
              ),
            ],
          ),
        ),
        data: (s) => RefreshIndicator(
          onRefresh: () => ref.refresh(revenueProvider.future),
          child: ContentWidth(
            maxWidth: 800,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Row(
                  _Stat('فروش کل', Formatters.price(s.total), Icons.payments_outlined),
                  _Stat('فروش امروز', Formatters.price(s.today), Icons.today_outlined),
                ),
                const SizedBox(height: 12),
                _Row(
                  _Stat('۳۰ روز اخیر', Formatters.price(s.last30), Icons.date_range_outlined),
                  _Stat('تحویل‌شده', Formatters.price(s.delivered), Icons.check_circle_outline),
                ),
                const SizedBox(height: 12),
                _Row(
                  _Stat('تعداد سفارش‌ها', Formatters.digits(s.orders), Icons.receipt_long_outlined),
                  _Stat('سفارش‌های لغوشده', Formatters.digits(s.cancelled), Icons.cancel_outlined),
                ),
                const SizedBox(height: 24),
                Text('فروش ۷ روز اخیر',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _DailyBars(days: s.daily),
                const SizedBox(height: 16),
                Text(
                  'فروش کل شامل همه‌ی سفارش‌ها به‌جز لغوشده‌هاست (پرداخت آنلاین هنوز فعال نیست).',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat {
  const _Stat(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class _Row extends StatelessWidget {
  const _Row(this.a, this.b);

  final _Stat a;
  final _Stat b;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _Card(a)),
          const SizedBox(width: 12),
          Expanded(child: _Card(b)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.stat);

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(stat.icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(stat.label,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: theme.colorScheme.outline)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              stat.value,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyBars extends StatelessWidget {
  const _DailyBars({required this.days});

  final List<DailyRevenue> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = days.fold<double>(0, (m, d) => d.total > m ? d.total : m);

    return Column(
      children: [
        for (final d in days)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  child: Text(Formatters.jalali(d.day),
                      style: theme.textTheme.bodySmall),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: max == 0 ? 0 : d.total / max,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(Formatters.price(d.total),
                        style: theme.textTheme.bodySmall),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}