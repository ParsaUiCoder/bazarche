import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/app_failure.dart';

class DailyRevenue {
  const DailyRevenue(this.day, this.total);

  final DateTime day;
  final double total;
}

class RevenueStats {
  const RevenueStats({
    required this.total,
    required this.delivered,
    required this.last30,
    required this.today,
    required this.orders,
    required this.cancelled,
    required this.daily,
  });

  final double total;
  final double delivered;
  final double last30;
  final double today;
  final int orders;
  final int cancelled;
  final List<DailyRevenue> daily;

  factory RevenueStats.fromJson(Map<String, dynamic> j) => RevenueStats(
    total: (j['total'] as num).toDouble(),
    delivered: (j['delivered'] as num).toDouble(),
    last30: (j['last30'] as num).toDouble(),
    today: (j['today'] as num).toDouble(),
    orders: (j['orders'] as num).toInt(),
    cancelled: (j['cancelled'] as num).toInt(),
    daily: [
      for (final d in (j['daily'] as List<dynamic>? ?? const []))
        DailyRevenue(
          DateTime.parse((d as Map<String, dynamic>)['day'] as String),
          (d['total'] as num).toDouble(),
        ),
    ],
  );
}

final revenueProvider = FutureProvider.autoDispose<RevenueStats>((ref) async {
  try {
    final data = await Supabase.instance.client.rpc('admin_revenue');
    return RevenueStats.fromJson(Map<String, dynamic>.from(data as Map));
  } catch (_) {
    throw const AppFailure('دریافت آمار درآمد ناموفق بود.');
  }
});