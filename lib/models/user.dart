enum Role { ADMIN, WAITER, CASHIER, SUPER_ADMIN }

class User {
  final int id;
  final String username;
  final String email;
  final Role role;
  final bool active;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.active,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'] ?? 'N/A',
      email: json['email'] ?? 'N/A',
      role: Role.values.firstWhere(
            (e) => e.name == json['role'],
        orElse: () => Role.WAITER,
      ),
      active: json['active'] ?? true,
    );
  }

  User copyWith({bool? active}) {
    return User(
      id: id,
      username: username,
      email: email,
      role: role,
      active: active ?? this.active,
    );
  }
}
