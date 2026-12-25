class Validators {
  Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value, {String label = 'این فیلد'}) =>
      (value == null || value.trim().isEmpty) ? '$label را وارد کنید.' : null;

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'ایمیل را وارد کنید.';
    if (!_email.hasMatch(text)) return 'ایمیل معتبر نیست.';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'رمز عبور را وارد کنید.';
    if (text.length < 6) return 'رمز عبور باید حداقل ۶ کاراکتر باشد.';
    return null;
  }
}