import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/offers/domain/offer_timer.dart';

void main() {
  test('timer is active only when enabled and not expired', () {
    final future = DateTime.now().add(const Duration(hours: 1));
    final past = DateTime.now().subtract(const Duration(hours: 1));

    expect(OfferTimer(enabled: true, endsAt: future).isActive, isTrue);
    expect(OfferTimer(enabled: false, endsAt: future).isActive, isFalse);
    expect(OfferTimer(enabled: true, endsAt: past).isActive, isFalse);
  });

  test('parses a database row', () {
    final t = OfferTimer.fromJson({
      'enabled': true,
      'ends_at': '2030-01-01T00:00:00+00:00',
    });
    expect(t.enabled, isTrue);
    expect(t.endsAt.year, anyOf(2029, 2030));
  });
}