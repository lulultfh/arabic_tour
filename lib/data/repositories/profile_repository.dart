import 'dart:io';
import 'package:arabic_tour/data/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  Future<UserModel> getUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    var response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      final meta = user.userMetadata ?? {};
      final fullName =
          (meta['full_name'] ?? meta['name'] ?? user.email?.split('@')[0] ?? 'User')
              .toString()
              .trim();
      final avatarUrl =
          (meta['avatar_url'] ?? meta['picture'] ?? '').toString().trim();

      final payload = {
        'id': user.id,
        'full_name': fullName.isEmpty ? 'User' : fullName,
        'phone': (meta['phone'] ?? '').toString().trim(),
        'nationality': (meta['nationality'] ?? '').toString().trim(),
        'preferred_language':
            (meta['preferred_language'] ?? 'en').toString().toLowerCase(),
        'avatar_url': avatarUrl,
        'is_active': true,
        'role': 'traveler',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

      response = await _supabase
          .from('profiles')
          .upsert(payload, onConflict: 'id')
          .select()
          .maybeSingle();
    }

    if (response == null) {
      throw Exception('Profil pengguna tidak ditemukan.');
    }

    return UserModel.fromJson({
      ...response,
      'email': user.email ?? response['email'] ?? '',
    });
  }

  Future<String?> updateProfile({
    required String fullName,
    required String phone,
    required String nationality,
    File? selectedImageFile,
    Uint8List? selectedImageBytes,
    required String? currentAvatarUrl,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Sesi pengguna berakhir.');
    }

    String? avatarUrl = currentAvatarUrl;

    if (selectedImageFile != null || selectedImageBytes != null) {
      final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storageRef = _supabase.storage.from('profile-image');

      if (kIsWeb) {
        if (selectedImageBytes == null) {
          throw Exception('Bytes gambar tidak tersedia.');
        }
        await storageRef.uploadBinary(
          fileName,
          selectedImageBytes,
          fileOptions: const FileOptions(upsert: true),
        );
      } else {
        if (selectedImageFile == null) {
          throw Exception('File gambar tidak tersedia.');
        }
        await storageRef.upload(
          fileName,
          selectedImageFile,
          fileOptions: const FileOptions(upsert: true),
        );
      }

      avatarUrl = storageRef.getPublicUrl(fileName);
    }

    await _supabase.from('profiles').upsert({
      'id': user.id,
      'full_name': fullName,
      'phone': phone,
      'nationality': nationality,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'id');

    return avatarUrl;
  }
}