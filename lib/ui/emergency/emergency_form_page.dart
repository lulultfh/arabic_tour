import 'package:arabic_tour/bloc/emergency/emergency_bloc.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/emergency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Form tambah / edit kontak darurat (admin).
/// Admin cukup mengisi nama Indonesia dan nomor. Nama Inggris dan Arab
/// diterjemahkan otomatis saat disimpan, lalu langsung masuk ke database.
/// Harus berada di bawah `BlocProvider<EmergencyBloc>` (pakai BlocProvider.value).
class EmergencyFormPage extends StatefulWidget {
  final EmergencyContactModel? existingContact;

  const EmergencyFormPage({super.key, this.existingContact});

  @override
  State<EmergencyFormPage> createState() => _EmergencyFormPageState();
}

class _EmergencyFormPageState extends State<EmergencyFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameIdController;
  late final TextEditingController _phoneController;

  late bool _isActive;
  bool _isSaving = false;

  bool get _isEditing => widget.existingContact != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existingContact;
    _nameIdController = TextEditingController(text: c?.name_id);
    _phoneController = TextEditingController(text: c?.phone);
    _isActive = c?.is_active ?? true;
  }

  @override
  void dispose() {
    _nameIdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final nameId = _nameIdController.text.trim();
    final phone = _phoneController.text.trim();
    final existing = widget.existingContact;

    // Terjemahan ulang hanya jika nama Indonesia berubah (atau tambah baru).
    String nameEn;
    String nameAr;
    if (existing != null &&
        existing.name_id?.trim() == nameId &&
        (existing.name_en?.trim().isNotEmpty ?? false) &&
        existing.name_ar.trim().isNotEmpty) {
      nameEn = existing.name_en!;
      nameAr = existing.name_ar;
    } else {
      nameEn = await LocalizationHelperService.translateFromId(nameId, 'en');
      nameAr = await LocalizationHelperService.translateFromId(nameId, 'ar');
    }

    if (!mounted) return;

    final contact = EmergencyContactModel(
      id: existing?.id ?? '',
      name_id: nameId,
      name_en: nameEn,
      name_ar: nameAr,
      phone: phone,
      is_active: _isActive,
    );

    final bloc = context.read<EmergencyBloc>();
    if (_isEditing) {
      bloc.add(UpdateEmergencyContactRequested(existing!.id, contact));
    } else {
      bloc.add(AddEmergencyContactRequested(contact));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EmergencyBloc, EmergencyState>(
      listener: (context, state) {
        if (!_isSaving) return;
        if (state is EmergencyActionSuccess) {
          Navigator.pop(context, true);
        } else if (state is EmergencyError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.lightSage,
        appBar: AppBar(
          backgroundColor: AppColors.darkRed,
          foregroundColor: AppColors.white,
          title: Text(_isEditing ? 'Edit Kontak' : 'Tambah Kontak'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CustomTextField(
                controller: _nameIdController,
                hintText: 'Nama (Indonesia) *',
                prefixIcon: Icons.badge_outlined,
                validator: _required,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 14),
                child: Text(
                  'Cukup isi nama dalam bahasa Indonesia. '
                  'Inggris dan Arab diterjemahkan otomatis.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ),
              CustomTextField(
                controller: _phoneController,
                hintText: 'Nomor telepon *',
                prefixIcon: Icons.call_outlined,
                keyboardType: TextInputType.phone,
                validator: _required,
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Aktif (tampil ke pengguna)',
                    style: TextStyle(fontSize: 14),
                  ),
                  value: _isActive,
                  activeThumbColor: AppColors.darkOlive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: _isEditing ? 'Simpan Perubahan' : 'Tambah Kontak',
                icon: Icons.check,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bagian ini wajib diisi';
    return null;
  }
}
