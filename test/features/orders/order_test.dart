import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/orders/domain/entities/order.dart';

void main() {
  test('parses an order from a database row', () {
    final order = Order.fromJson({
      'id': 7,
      'items': [
        {'id': 1, 'title': 'a', 'image': '', 'unit_price': 1000, 'quantity': 2},
        {'id': 2, 'title': 'b', 'image': '', 'unit_price': 500.5, 'quantity': 1},
      ],
      'total': 2500.5,
      'status': 'shipped',
      'recipient': 'علی',
      'phone': '09123456789',
      'province': 'تهران',
      'city': 'تهران',
      'address': 'خیابان آزادی',
      'postal_code': '1234567890',
      'created_at': '2026-12-19T10:00:00+00:00',
    });

    expect(order.status, OrderStatus.shipped);
    expect(order.itemCount, 3);
    expect(order.items.first.total, 2000);
    expect(order.total, 2500.5);
  });

  test('unknown status falls back to pending', () {
    expect(OrderStatus.parse('weird'), OrderStatus.pending);
  });
}