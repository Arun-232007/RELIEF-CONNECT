import '../core/enums/user_role.dart';

class User {
  final String id;
  final String name;
  final String phoneNumber;
  final UserRole role;
  final String preferredLanguage;

  const User({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.role,
    required this.preferredLanguage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      role: UserRole.values.firstWhere(
        (role) => role.value == json['role'],
      ),
      preferredLanguage:
          json['preferred_language'] as String? ?? 'en',
    );
  }

  // Compatibility aliases used by admin/NGO UI.
  String get phone => phoneNumber;
  bool get isActive => true;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'role': role.value,
      'preferred_language': preferredLanguage,
    };
  }
}