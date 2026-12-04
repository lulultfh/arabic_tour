import 'dart:io';

import 'package:arabic_tour/bloc/profile/profile_bloc.dart';
import 'package:arabic_tour/bloc/profile/profile_event.dart';
import 'package:arabic_tour/bloc/profile/profile_state.dart';
import 'package:arabic_tour/core/services/country_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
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

  // ------------------------------------------------------------- state ---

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
    _emailController.text = Supabase.instance.client.auth.currentUser?.email ?? '';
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
    required String title,
    required bool showDialCode,
    required String? selectedName,
    required ValueChanged<Country> onSelected,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _CountryPickerSheet(
        countries: _countries,
        title: title,
        showDialCode: showDialCode,
        selectedName: selectedName,
        searchHint: l10n.searchCountry,
      ),
    );

    if (result != null) onSelected(result);
  }

  void _onSave() {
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
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.landingInk),
        title: Text(
          l10n.editProfile,
          style: const TextStyle(
            color: AppColors.landingInk,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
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
                backgroundColor: AppColors.success,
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
              child: CircularProgressIndicator(color: AppColors.landingForest),
            );
          }

          final bool isUpdating = state is ProfileUpdating;

          return SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAvatarSection(isUpdating, l10n),
                          const SizedBox(height: 24),

                          _SectionCard(
                            title: l10n.personalInfo,
                            children: [
                              _FieldLabel(l10n.fullName),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                style: _inputTextStyle,
                                decoration: _inputDecoration(hint: l10n.enterYourName),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? l10n.nameRequired
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              _FieldLabel(l10n.nationality),
                              _buildNationalityField(l10n),
                            ],
                          ),
                          const SizedBox(height: 16),

                          _SectionCard(
                            title: l10n.contactInfo,
                            children: [
                              _FieldLabel(l10n.phoneNumber),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildDialCodeField(l10n),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      style: _inputTextStyle,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: _inputDecoration(hint: '812 3456 7890'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _FieldLabel(l10n.emailAddress),
                              TextFormField(
                                controller: _emailController,
                                readOnly: true,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.mutedText,
                                ),
                                decoration: _inputDecoration(
                                  hint: l10n.emailAddress,
                                  readOnly: true,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.emailCannotChange,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.pageBackground,
                    border: Border(top: BorderSide(color: AppColors.softBorder)),
                  ),
                  child: PrimaryButton(
                    text: l10n.saveChanges,
                    isLoading: isUpdating,
                    backgroundColor: AppColors.landingInk,
                    textColor: AppColors.landingText,
                    borderRadius: 26,
                    onPressed: isUpdating ? null : _onSave,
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
    final hasNetwork = _currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty;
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
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.landingForest, width: 3),
                  ),
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.mistChip,
                    backgroundImage: provider,
                    child: (!hasLocal && !hasNetwork)
                        ? const Icon(Icons.person, size: 52, color: Color(0xFF8FA394))
                        : null,
                  ),
                ),
                PositionedDirectional(
                  end: 2,
                  bottom: 2,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.landingForest,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.pageBackground, width: 3),
                    ),
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      size: 16,
                      color: AppColors.landingText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: isUpdating ? null : _pickImage,
            style: TextButton.styleFrom(foregroundColor: AppColors.landingForest),
            child: Text(
              l10n.changeProfilePicture,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildDialCodeField(AppLocalizations l10n) {
    return _SelectorBox(
      onTap: () => _openCountryPicker(
        title: l10n.phoneNumber,
        showDialCode: true,
        selectedName: _phoneCountry?.name,
        onSelected: (c) => setState(() => _phoneCountry = c),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_phoneCountry?.flag ?? '🇮🇩', style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 6),
          Text(
            _phoneCountry?.dialCode ?? '+62',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.landingInk,
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: AppColors.mutedText),
        ],
      ),
    );
  }

  Widget _buildNationalityField(AppLocalizations l10n) {
    final country = _findCountryByName(_nationality);
    final isEmpty = _nationality == null || _nationality!.isEmpty;

    return _SelectorBox(
      onTap: () => _openCountryPicker(
        title: l10n.nationality,
        showDialCode: false,
        selectedName: _nationality,
        onSelected: (c) => setState(() => _nationality = c.name),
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
                color: isEmpty ? const Color(0xFF6B7A70) : AppColors.landingInk,
              ),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: AppColors.mutedText),
        ],
      ),
    );
  }

  static const TextStyle _inputTextStyle = TextStyle(
    fontSize: 15,
    color: AppColors.landingInk,
  );

  OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  InputDecoration _inputDecoration({String? hint, bool readOnly = false}) {
    const errorColor = Color(0xFFC2343A);
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF6B7A70), fontSize: 15),
      filled: true,
      fillColor: readOnly ? const Color(0xFFE9EEE7) : AppColors.pageBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      suffixIcon: readOnly
          ? const Icon(Icons.lock_outline, size: 18, color: AppColors.mutedText)
          : null,
      enabledBorder: _border(AppColors.softBorder),
      border: _border(AppColors.softBorder),
      focusedBorder: _border(AppColors.landingForest, 1.5),
      errorBorder: _border(errorColor),
      focusedErrorBorder: _border(errorColor, 1.5),
      errorStyle: const TextStyle(color: errorColor, fontSize: 12),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x140F1F17), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.landingInk,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.landingForest,
        ),
      ),
    );
  }
}

/// Kotak yang tampak seperti kolom isian tetapi membuka pemilih negara.
class _SelectorBox extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _SelectorBox({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pageBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.softBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final List<Country> countries;
  final String title;
  final bool showDialCode;
  final String? selectedName;
  final String searchHint;

  const _CountryPickerSheet({
    required this.countries,
    required this.title,
    required this.showDialCode,
    required this.selectedName,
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
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.softBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.landingInk,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(fontSize: 15, color: AppColors.landingInk),
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    hintStyle: const TextStyle(color: Color(0xFF6B7A70)),
                    prefixIcon: const Icon(Icons.search, color: AppColors.mutedText),
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.softBorder),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.softBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.landingForest,
                        width: 1.5,
                      ),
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
                    final selected = c.name == widget.selectedName;
                    return ListTile(
                      selected: selected,
                      selectedTileColor: AppColors.mistChip,
                      leading: Text(c.flag, style: const TextStyle(fontSize: 26)),
                      title: Text(
                        c.name,
                        style: TextStyle(
                          color: AppColors.landingInk,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(Icons.check_circle, color: AppColors.landingForest)
                          : widget.showDialCode
                              ? Text(
                                  c.dialCode,
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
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