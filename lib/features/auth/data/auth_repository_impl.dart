import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/app_failure.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';
import 'auth_error_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Stream<AppUser?> watch() => _client.auth.onAuthStateChange
      .asyncMap((state) => _resolve(state.session?.user));

  Future<AppUser?> _resolve(User? user) async {
    if (user == null) return null;

    var name = '';
    var role = UserRole.user;
    try {
      final row = await _client
          .from('profiles')
          .select('full_name, role')
          .eq('id', user.id)
          .maybeSingle();
      if (row != null) {
        name = (row['full_name'] as String?) ?? '';
        role = row['role'] == 'admin' ? UserRole.admin : UserRole.user;
      }
    } catch (_) {
      // خطای پروفایل نباید ورود را خراب کند؛ با نقش کاربر عادی ادامه می‌دهیم.
    }

    return AppUser(
      id: user.id,
      email: user.email ?? '',
      fullName: name,
      role: role,
    );
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth
          .signInWithPassword(email: email.trim(), password: password);
    } catch (e) {
      throw mapAuthError(e);
    }
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );
      if (response.session == null) {
        throw const AppFailure(
          'ثبت‌نام انجام شد ولی تأیید ایمیل لازم است. ایمیل خود را بررسی کنید.',
        );
      }
    } catch (e) {
      throw mapAuthError(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw mapAuthError(e);
    }
  }
}