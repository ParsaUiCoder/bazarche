import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// کاربر فعلی را هر بار که وضعیت ورود عوض شود می‌دهد (null = وارد نشده).
  Stream<AppUser?> watch();

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();
}