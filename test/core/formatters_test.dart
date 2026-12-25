import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/core/utils/formatters.dart';

void main() {
  test('price groups thousands and uses Persian digits', () {
    expect(Formatters.price(12500000), '۱۲٬۵۰۰٬۰۰۰ تومان');
    expect(Formatters.price(950), '۹۵۰ تومان');
  });

  test('rating uses Persian decimal separator', () {
    expect(Formatters.rating(4.5), '۴٫۵');
  });

  test('normalize unifies Arabic letters', () {
    expect(Formatters.normalize('كتاب يك'), 'کتاب یک');
  });
}