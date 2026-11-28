class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isActive = true,
    this.phone,
    this.avatarPath,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final String? phone;
  final String? avatarPath;

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int,
    name: map['name'] as String,
    email: map['email'] as String,
    role: map['role'] as String,
    isActive: map['is_active'] == 1,
    phone: map['phone'] as String?,
    avatarPath: map['avatar_path'] as String?,
  );
}
