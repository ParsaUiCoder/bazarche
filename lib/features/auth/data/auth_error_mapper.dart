import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/app_failure.dart';

/// خطاهای Supabase را به پیام فارسی ساده تبدیل می‌کند.
AppFailure mapAuthError(Object error) {
  if (error is AppFailure) return error;

  if (error is AuthException) {
    final msg = error.message.toLowerCase();

    if (error is AuthRetryableFetchException) {
      return const AppFailure('اتصال اینترنت برقرار نیست.');
    }
    if (msg.contains('invalid login credentials')) {
      return const AppFailure('ایمیل یا رمز عبور اشتباه است.');
    }
    if (msg.contains('already registered')) {
      return const AppFailure('این ایمیل قبلاً ثبت‌نام شده است.');
    }
    if (msg.contains('password should be')) {
      return const AppFailure('رمز عبور باید حداقل ۶ کاراکتر باشد.');
    }
    if (msg.contains('email not confirmed')) {
      return const AppFailure('ایمیل شما هنوز تأیید نشده است.');
    }
    if (msg.contains('rate limit')) {
      return const AppFailure('تعداد تلاش‌ها زیاد است. کمی بعد دوباره امتحان کنید.');
    }
    return const AppFailure('ورود یا ثبت‌نام ناموفق بود.');
  }

  final type = error.runtimeType.toString();
  if (type.contains('SocketException') || type.contains('ClientException')) {
    return const AppFailure('اتصال اینترنت برقرار نیست.');
  }
  return const AppFailure('خطای ناشناخته رخ داد.');
}