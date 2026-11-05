import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_event.dart';
import 'profile_state.dart';
import 'package:arabic_tour/data/repositories/profile_repository.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;

  ProfileBloc({required this.repository}) : super(ProfileInitial()) {
    on<LoadUserProfile>(_onLoadUserProfile);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final userModel = await repository.getUserProfile();
      emit(ProfileLoaded(user: userModel));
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
      await repository.updateProfile(
        fullName: event.fullName,
        phone: event.phone,
        nationality: event.nationality,
        selectedImageFile: event.selectedImageFile,
        selectedImageBytes: event.selectedImageBytes,
        currentAvatarUrl: event.currentAvatarUrl,
      );

      emit(const ProfileUpdateSuccess());
    } catch (e) {
      emit(ProfileError('Gagal memperbarui profil: $e'));
    }
  }
}