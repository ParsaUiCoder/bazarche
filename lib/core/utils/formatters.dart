import 'package:shamsi_date/shamsi_date.dart';

class Formatters {
  Formatters._();

  /// تبدیل ارقام انگلیسی به فارسی.
  static String digits(Object value) {
    const en = '0123456789';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    var text = value.toString();
    for (var i = 0; i < en.length; i++) {
      text = text.replaceAll(en[i], fa[i]);
    }
    return text;
  }

  /// تبدیل ارقام فارسی و عربی به انگلیسی (برای اعتبارسنجی ورودی).
  static String toEnglishDigits(String input) {
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    var text = input;
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
    }
    return text;
  }

  /// قیمت به تومان با جداکننده‌ی هزارگان و ارقام فارسی.
  static String price(double value) => '${_group(value.round())} تومان';

  /// امتیاز با ممیز فارسی، مثل «۴٫۵».
  static String rating(double value) =>
      digits(value.toStringAsFixed(1)).replaceAll('.', '٫');

  /// تاریخ شمسی مثل «۱۴۰۵/۰۹/۲۸».
  static String jalali(DateTime date) {
    final j = Jalali.fromDateTime(date.toLocal());
    final m = j.month.toString().padLeft(2, '0');
    final d = j.day.toString().padLeft(2, '0');
    return digits('${j.year}/$m/$d');
  }

  /// یکسان‌سازی «ي/ك» عربی با «ی/ک» فارسی برای جستجو.
  static String normalize(String input) =>
      input.replaceAll('ي', 'ی').replaceAll('ك', 'ک').trim();

  static String _group(int n) {
    final s = n.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('٬');
      buffer.write(s[i]);
    }
    return digits(buffer.toString());
  }
}