import 'dart:io';
import 'package:arabic_tour/data/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<UserModel> getUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return UserModel.fromJson(response);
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
        await storageRef.uploadBinary(
          fileName,
          selectedImageBytes!,
          fileOptions: const FileOptions(upsert: true),
        );
      } else {
        await storageRef.upload(
          fileName,
          selectedImageFile!,
          fileOptions: const FileOptions(upsert: true),
        );
      }

      avatarUrl = storageRef.getPublicUrl(fileName);
    }

    await _supabase.from('profiles').update({
      'full_name': fullName,
      'phone': phone,
      'nationality': nationality,
      'avatar_url': avatarUrl,
    }).eq('id', user.id);

    return avatarUrl;
  }
}