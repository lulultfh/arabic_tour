import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String full_name;
  final String email;
  final String phone;
  final String nationality;
  final String avatar_url;
  final String preferred_language;
  final bool is_active; 
  final String role;

  const UserModel({
    required this.id,
    required this.full_name,
    required this.email,
    required this.phone,
    required this.nationality,
    required this.avatar_url,
    required this.preferred_language,
    required this.is_active,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      full_name: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      nationality: json['nationality'] ?? '',
      avatar_url: json['avatar_url'] ?? '',
      preferred_language: json['preferred_language'] ?? 'ar',
      is_active: json['is_active'] ?? true, 
      role: json['role'] ?? 'traveler',
    );
  }

  @override
  List<Object?> get props => [
        id,
        full_name,
        email,
        phone,
        nationality,
        avatar_url,
        preferred_language,
        is_active,
        role,
      ];
}