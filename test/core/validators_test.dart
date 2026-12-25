import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/core/utils/validators.dart';

void main() {
  test('email validation', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('abc'), isNotNull);
    expect(Validators.email('a@b.com'), isNull);
  });

  test('password needs at least 6 characters', () {
    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });
}