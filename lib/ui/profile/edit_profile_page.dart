import 'dart:io';
import 'package:arabic_tour/bloc/profile/profile_bloc.dart';
import 'package:arabic_tour/bloc/profile/profile_event.dart';
import 'package:arabic_tour/bloc/profile/profile_state.dart';
import 'package:arabic_tour/core/services/country_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  File? _selectedImageFile;
  Uint8List? _selectedImageBytes;
  String? _currentAvatarUrl;
  bool _isInitialized = false;

  List<Country> _countries = [];
  bool _countriesLoaded = false;
  ProfileLoaded? _pendingProfile;

  Country? _phoneCountry;
  String? _nationality;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();

    CountryService.fetch().then((list) {
      if (!mounted) return;
      setState(() {
        _countries = list;
        _countriesLoaded = true;
      });
      _tryInitProfile();
    });

    context.read<ProfileBloc>().add(LoadUserProfile());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _tryInitProfile() {
    if (_isInitialized || !_countriesLoaded || _pendingProfile == null) return;
    final state = _pendingProfile!;

    _nameController.text = state.user.full_name;
    _parsePhone(state.user.phone);
    _emailController.text =
        Supabase.instance.client.auth.currentUser?.email ?? '';
    _nationality = state.user.nationality.trim().isEmpty
        ? null
        : state.user.nationality.trim();
    _currentAvatarUrl = state.user.avatar_url;
    _isInitialized = true;

    if (mounted) setState(() {});
  }

  void _parsePhone(String raw) {
    var p = raw.trim().replaceAll(RegExp(r'[\s\-]'), '');

    _phoneCountry = _countries.firstWhere(
      (c) => c.dialCode == '+62',
      orElse: () => _countries.first,
    );

    if (p.startsWith('+')) {
      final sorted = [..._countries]
        ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
      for (final c in sorted) {
        if (p.startsWith(c.dialCode)) {
          _phoneCountry = c;
          p = p.substring(c.dialCode.length);
          break;
        }
      }
    } else if (p.startsWith('0')) {
      p = p.substring(1);
    }

    _phoneController.text = p;
  }

  String _buildFullPhone() {
    var number = _phoneController.text.trim();
    if (number.isEmpty) return '';
    if (number.startsWith('0')) number = number.substring(1);
    return '${_phoneCountry?.dialCode ?? '+62'}$number';
  }

  Country? _findCountryByName(String? name) {
    if (name == null || name.trim().isEmpty) return null;
    for (final c in _countries) {
      if (c.name.toLowerCase() == name.trim().toLowerCase()) return c;
    }
    return null;
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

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

  Future<void> _openCountryPicker({
    required bool showDialCode,
    required ValueChanged<Country> onSelected,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CountryPickerSheet(
        countries: _countries,
        showDialCode: showDialCode,
        searchHint: l10n.searchCountry,
      ),
    );

    if (result != null) onSelected(result);
  }

  void _onSave(AppLocalizations l10n) {
    if (_formKey.currentState!.validate()) {
      context.read<ProfileBloc>().add(
            UpdateProfileRequested(
              fullName: _nameController.text.trim(),
              phone: _buildFullPhone(),
              nationality: _nationality ?? '',
              selectedImageFile: _selectedImageFile,
              selectedImageBytes: _selectedImageBytes,
              currentAvatarUrl: _currentAvatarUrl,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightSage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded && !_isInitialized) {
            _pendingProfile = state;
            _tryInitProfile();
          } else if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.profileUpdated),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context, true);
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading || !_countriesLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkRed),
            );
          }

          final bool isUpdating = state is ProfileUpdating;

          return SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ---------------- TITLE ----------------
                          Text(
                            l10n.editProfile,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ---------------- AVATAR ----------------
                          _buildAvatarSection(isUpdating, l10n),
                          const SizedBox(height: 32),

                          // ---------------- FULL NAME ----------------
                          _buildLabel(l10n.fullName),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration:
                                _inputDecoration(hint: l10n.enterYourName),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? l10n.nameRequired
                                : null,
                          ),
                          const SizedBox(height: 20),

                          // ---------------- PHONE ----------------
                          _buildLabel(l10n.phoneNumber),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDialCodeCard(),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration:
                                      _inputDecoration(hint: '812 3456 7890'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // ---------------- EMAIL ----------------
                          _buildLabel(l10n.emailAddress),
                          TextFormField(
                            controller: _emailController,
                            readOnly: true,
                            style: TextStyle(color: Colors.grey.shade600),
                            decoration:
                                _inputDecoration(hint: 'Email').copyWith(
                              fillColor: Colors.grey.shade200,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // ---------------- NATIONALITY ----------------
                          _buildLabel(l10n.nationality),
                          _buildNationalityCard(l10n),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),

                // ---------------- SAVE BUTTON ----------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isUpdating ? null : () => _onSave(l10n),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkRed,
                        disabledBackgroundColor:
                            AppColors.darkRed.withOpacity(0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isUpdating
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              l10n.saveChanges,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatarSection(bool isUpdating, AppLocalizations l10n) {
    final hasNetwork =
        _currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty;
    final hasLocal = _selectedImageBytes != null || _selectedImageFile != null;

    ImageProvider? provider;
    if (_selectedImageBytes != null) {
      provider = MemoryImage(_selectedImageBytes!);
    } else if (_selectedImageFile != null) {
      provider = FileImage(_selectedImageFile!);
    } else if (hasNetwork) {
      provider = NetworkImage(_currentAvatarUrl!);
    }

    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: isUpdating ? null : _pickImage,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.darkRed, width: 1.5),
              ),
              child: CircleAvatar(
                radius: 46,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: provider,
                child: (!hasLocal && !hasNetwork)
                    ? const Icon(Icons.person, size: 46, color: Colors.white)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: isUpdating ? null : _pickImage,
            child: Text(
              l10n.changeProfilePicture,
              style: const TextStyle(
                color: AppColors.darkRed,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _buildDialCodeCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openCountryPicker(
        showDialCode: true,
        onSelected: (c) => setState(() => _phoneCountry = c),
      ),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_phoneCountry?.flag ?? '🇮🇩',
                style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 6),
            Text(
              _phoneCountry?.dialCode ?? '+62',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
          ],
        ),
      ),
    );
  }

  Widget _buildNationalityCard(AppLocalizations l10n) {
    final country = _findCountryByName(_nationality);
    final isEmpty = _nationality == null || _nationality!.isEmpty;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openCountryPicker(
        showDialCode: false,
        onSelected: (c) => setState(() => _nationality = c.name),
      ),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            if (country != null) ...[
              Text(country.flag, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                isEmpty ? l10n.selectNationality : _nationality!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  color:
                      isEmpty ? Colors.grey.shade500 : const Color(0xFF2D3748),
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.darkRed, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.error, width: 1.2),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final List<Country> countries;
  final bool showDialCode;
  final String searchHint;

  const _CountryPickerSheet({
    required this.countries,
    required this.showDialCode,
    required this.searchHint,
  });

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final filtered = widget.countries.where((c) {
      return c.name.toLowerCase().contains(q) || c.dialCode.contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  autofocus: false,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.lightSage,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final c = filtered[i];
                    return ListTile(
                      leading:
                          Text(c.flag, style: const TextStyle(fontSize: 26)),
                      title: Text(c.name),
                      trailing: widget.showDialCode
                          ? Text(
                              c.dialCode,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                      onTap: () => Navigator.pop(context, c),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}