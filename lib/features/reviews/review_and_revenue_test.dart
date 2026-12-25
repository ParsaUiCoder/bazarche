import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/admin/presentation/providers/revenue_providers.dart';
import 'package:shop_app/features/reviews/domain/review.dart';

void main() {
  test('parses a review with joined product title', () {
    final r = Review.fromJson({
      'id': 1,
      'product_id': 4,
      'user_id': 'u1',
      'author_name': '',
      'rating': 4,
      'comment': 'عالی',
      'created_at': '2026-12-20T10:00:00+00:00',
      'products': {'title': 'دریل'},
    });

    expect(r.authorName, 'کاربر');
    expect(r.productTitle, 'دریل');
    expect(r.rating, 4);
  });

  test('parses revenue stats', () {
    final s = RevenueStats.fromJson({
      'total': 1000,
      'delivered': 400.5,
      'last30': 900,
      'today': 100,
      'orders': 5,
      'cancelled': 1,
      'daily': [
        {'day': '2026-12-19', 'total': 300},
        {'day': '2026-12-20', 'total': 0},
      ],
    });

    expect(s.delivered, 400.5);
    expect(s.daily, hasLength(2));
    expect(s.daily.first.total, 300);
  });
}