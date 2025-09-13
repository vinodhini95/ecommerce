import 'package:objectbox/objectbox.dart';

@Entity()
class User {
  @Id()
  int id = 0;

  int apiId; // Original API ID
  String name;
  String username;
  String email;
  String? phone;
  String? website;
  DateTime createdAt;
  DateTime updatedAt;

  User({
    required this.apiId,
    required this.name,
    required this.username,
    required this.email,
    this.phone,
    this.website,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert from JSON (API response)
  factory User.fromJson(Map<String, dynamic> json) {
    final user = User(
      apiId: json['id'] ?? 0,
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      website: json['website'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return user;
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'website': website,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
