import 'user_role.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.merchantId,
  });

  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String? merchantId;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      name: (json['name'] ?? json['full_name'] ?? json['email'] ?? 'Usuario')
          .toString(),
      role: UserRole.fromRaw(json['role']?.toString()) ?? UserRole.customer,
      merchantId: json['merchant_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'role': role.name,
        'merchant_id': merchantId,
      };
}
