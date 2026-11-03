import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_event.dart';
import 'profile_state.dart';
import 'package:arabic_tour/data/models/user_model.dart'; 

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final SupabaseClient supabase = Supabase.instance.client;

  ProfileBloc() : super(ProfileInitial()) {
    on<LoadUserProfile>(_onLoadUserProfile);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        UserModel userModel = UserModel.fromJson(response);
        emit(ProfileLoaded(user: userModel));
      } else {
        emit(const ProfileError('Pengguna tidak ditemukan'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileUpdating());
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        emit(const ProfileError('Sesi pengguna berakhir'));
        return;
      }

      String? avatarUrl = event.currentAvatarUrl;

      if (event.selectedImageFile != null || event.selectedImageBytes != null) {
        final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageResponse = supabase.storage.from('avatars');

        if (kIsWeb) {
          await storageResponse.uploadBinary(fileName, event.selectedImageBytes!);
        } else {
          await storageResponse.upload(fileName, event.selectedImageFile!);
        }

        avatarUrl = storageResponse.getPublicUrl(fileName);
      }
      
      await supabase.from('profiles').update({
        'full_name': event.fullName,
        'phone': event.phone,
        'email': event.email,
        'nationality': event.nationality,
        'avatar_url': avatarUrl,
      }).eq('id', user.id);

      emit(const ProfileUpdateSuccess());
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}