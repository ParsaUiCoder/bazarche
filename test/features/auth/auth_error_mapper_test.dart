import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/auth/data/auth_error_mapper.dart';
import 'package:shop_app/features/auth/domain/entities/app_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('maps wrong credentials to a Persian message', () {
    final failure = mapAuthError(AuthException('Invalid login credentials'));
    expect(failure.message, 'ایمیل یا رمز عبور اشتباه است.');
  });

  test('maps duplicate email', () {
    final failure = mapAuthError(AuthException('User already registered'));
    expect(failure.message, 'این ایمیل قبلاً ثبت‌نام شده است.');
  });

  test('unknown errors get a generic message', () {
    expect(mapAuthError(Exception('boom')).message, 'خطای ناشناخته رخ داد.');
  });

  test('admin role and display name', () {
    const admin = AppUser(
      id: '1',
      email: 'a@b.com',
      fullName: '',
      role: UserRole.admin,
    );
    expect(admin.isAdmin, isTrue);
    expect(admin.displayName, 'a@b.com');
  });
}