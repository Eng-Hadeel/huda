enum UserRole { customer, admin }

class AppUser {
  final int? id;
  final String name;
  final String email;
  final String password;
  final UserRole role;

  const AppUser({this.id, required this.name, required this.email,
    required this.password, required this.role});

  Map<String, Object?> toMap() => {
    'id': id, 'name': name, 'email': email, 'password': password,
    'role': role.name,
  };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int?, name: map['name'] as String,
    email: map['email'] as String, password: map['password'] as String,
    role: UserRole.values.firstWhere((r) => r.name == map['role'], orElse: () => UserRole.customer),
  );
}
