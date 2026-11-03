import 'dart:io';
import 'package:arabic_tour/bloc/profile/profile_bloc.dart';
import 'package:arabic_tour/bloc/profile/profile_event.dart';
import 'package:arabic_tour/bloc/profile/profile_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _nationalityController;

  File? _selectedImageFile;
  Uint8List? _selectedImageBytes;
  String? _currentAvatarUrl;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _nationalityController = TextEditingController();
    
    context.read<ProfileBloc>().add(LoadUserProfile());
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (image != null) {
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageFile = null;
        });
      } else {
        setState(() {
          _selectedImageFile = File(image.path);
          _selectedImageBytes = null;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded && !_isInitialized) {
            _nameController.text = state.user.full_name;
            _phoneController.text = state.user.phone;
            
            final currentUserEmail = Supabase.instance.client.auth.currentUser?.email ?? '';
            _emailController.text = currentUserEmail;

            _nationalityController.text = state.user.nationality;
            _currentAvatarUrl = state.user.avatar_url;
            _isInitialized = true;
          } else if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: Colors.green),
            );
            Navigator.pop(context, true);
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.darkRed));
          }

          final bool isUpdating = state is ProfileUpdating;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage: _selectedImageBytes != null
                              ? MemoryImage(_selectedImageBytes!) as ImageProvider
                              : _selectedImageFile != null
                                  ? FileImage(_selectedImageFile!) as ImageProvider
                                  : (_currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty
                                      ? NetworkImage(_currentAvatarUrl!) as ImageProvider
                                      : null),
                          child: (_selectedImageBytes == null && 
                                  _selectedImageFile == null && 
                                  (_currentAvatarUrl == null || _currentAvatarUrl!.isEmpty))
                              ? const Icon(Icons.person, size: 50, color: Colors.white)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: isUpdating ? null : _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.darkRed,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Full Name
                  TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration('Full Name'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nama tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),

                  // Phone Number
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration('Phone Number'),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _emailController,
                    readOnly: true, 
                    decoration: _inputDecoration('Email').copyWith(
                      fillColor: Colors.grey.shade200, 
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nationalityController,
                    decoration: _inputDecoration('Nationality'),
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isUpdating
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                context.read<ProfileBloc>().add(
                                      UpdateProfileRequested(
                                        fullName: _nameController.text.trim(),
                                        phone: _phoneController.text.trim(),
                                        nationality: _nationalityController.text.trim(),
                                        selectedImageFile: _selectedImageFile,
                                        selectedImageBytes: _selectedImageBytes,
                                        currentAvatarUrl: _currentAvatarUrl,
                                      ),
                                    );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkRed,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isUpdating
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Save Changes',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }
}