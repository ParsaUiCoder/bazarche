enum UserRole { user, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;

  String get displayName => fullName.isEmpty ? email : fullName;
}