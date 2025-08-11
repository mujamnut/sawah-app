class AppUser {
  final String id;
  final String name;
  final String email;
  final String? password;
  final String role;
  final String? phone;
  final DateTime? createdAt;
  final String? userId; // link to auth.users if present

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.password,
    this.phone,
    this.createdAt,
    this.userId,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      role: (map['role'] ?? '') as String,
      password: map['password'] as String?,
      phone: map['phone'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      userId: map['user_id'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'created_at': createdAt?.toIso8601String(),
      'user_id': userId,
    };
  }
}
