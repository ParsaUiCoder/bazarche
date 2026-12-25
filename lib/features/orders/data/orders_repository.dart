import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/app_failure.dart';
import '../../cart/domain/entities/cart_item.dart';
import '../domain/entities/order.dart';

class ShippingInfo {
  const ShippingInfo({
    required this.recipient,
    required this.phone,
    required this.province,
    required this.city,
    required this.address,
    required this.postalCode,
  });

  final String recipient;
  final String phone;
  final String province;
  final String city;
  final String address;
  final String postalCode;
}

class OrdersRepository {
  const OrdersRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'orders';

  Future<int> place(List<CartItem> items, ShippingInfo info) async {
    try {
      final id = await _client.rpc('place_order', params: {
        'p_items': [
          for (final i in items) {'id': i.product.id, 'quantity': i.quantity},
        ],
        'p_recipient': info.recipient,
        'p_phone': info.phone,
        'p_province': info.province,
        'p_city': info.city,
        'p_address': info.address,
        'p_postal_code': info.postalCode,
      });
      return (id as num).toInt();
    } on PostgrestException catch (e) {
      if (e.message.contains('out of stock')) {
        throw const AppFailure('موجودی برخی کالاها کافی نیست. سبد را بررسی کنید.');
      }
      if (e.message.contains('invalid items')) {
        throw const AppFailure(
          'برخی کالاهای سبد دیگر موجود نیستند. سبد را بررسی کنید.',
        );
      }
      throw const AppFailure('ثبت سفارش ناموفق بود.');
    } catch (_) {
      throw const AppFailure('اتصال اینترنت برقرار نیست.');
    }
  }

  Future<List<Order>> mine(String userId) => _fetch(userId: userId);

  /// فقط برای ادمین کار می‌کند (RLS).
  Future<List<Order>> all() => _fetch();

  Future<void> updateStatus(int id, OrderStatus status) async {
    try {
      await _client.from(_table).update({'status': status.name}).eq('id', id);
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const AppFailure('اجازه‌ی این کار را ندارید.');
      }
      throw const AppFailure('تغییر وضعیت ناموفق بود.');
    } catch (_) {
      throw const AppFailure('اتصال اینترنت برقرار نیست.');
    }
  }

  Future<List<Order>> _fetch({String? userId}) async {
    try {
      var query = _client.from(_table).select();
      if (userId != null) query = query.eq('user_id', userId);
      final rows = await query.order('created_at', ascending: false);
      return rows.map(Order.fromJson).toList();
    } catch (_) {
      throw const AppFailure('دریافت سفارش‌ها ناموفق بود.');
    }
  }
}