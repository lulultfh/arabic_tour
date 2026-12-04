import 'package:equatable/equatable.dart';

class EmergencyContactModel extends Equatable {
  final String id;
  final String name_ar;
  final String? name_en;
  final String? name_id;
  final String phone;
  final bool is_active;
  final DateTime? created_at;
  final DateTime? updated_at;

  const EmergencyContactModel({
    required this.id,
    required this.name_ar,
    this.name_en,
    this.name_id,
    required this.phone,
    required this.is_active,
    this.created_at,
    this.updated_at,
  });

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      id: json['id'] ?? '',
      name_ar: json['name_ar'] ?? '',
      name_en: json['name_en'],
      name_id: json['name_id'],
      phone: json['phone'] ?? '',
      is_active: json['is_active'] ?? true,
      created_at: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updated_at: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': name_ar,
      'name_en': name_en,
      'name_id': name_id,
      'phone': phone,
      'is_active': is_active,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name_ar,
        name_en,
        name_id,
        phone,
        is_active,
        created_at,
        updated_at,
      ];
}