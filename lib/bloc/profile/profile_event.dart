import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserProfile extends ProfileEvent {}

class UpdateProfileRequested extends ProfileEvent {
  final String fullName;
  final String phone;
  final String email;
  final String nationality;
  final File? selectedImageFile;
  final Uint8List? selectedImageBytes;
  final String? currentAvatarUrl;

  const UpdateProfileRequested({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.nationality,
    this.selectedImageFile,
    this.selectedImageBytes,
    this.currentAvatarUrl,
  });

  @override
  List<Object?> get props => [
        fullName,
        phone,
        email,
        nationality,
        selectedImageFile,
        selectedImageBytes,
        currentAvatarUrl,
      ];
}