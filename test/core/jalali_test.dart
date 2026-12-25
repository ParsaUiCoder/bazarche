import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/core/utils/formatters.dart';

void main() {
  test('converts Gregorian to Jalali with Persian digits', () {
    expect(Formatters.jalali(DateTime(2026, 12, 19)), '۱۴۰۵/۰۹/۲۸');
  });

  test('toEnglishDigits handles Persian and Arabic digits', () {
    expect(Formatters.toEnglishDigits('۰۹۱۲٣٤٥'), '0912345');
  });
}