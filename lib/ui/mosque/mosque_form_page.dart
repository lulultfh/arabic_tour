import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_event.dart';
import 'package:arabic_tour/bloc/mosque/mosque_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/mosque.dart';

/// Form tambah / edit masjid.
/// - initialMosque: hasil pencarian OpenStreetMap (belum tersimpan, id null)
/// - existingMosque: masjid dari database yang sedang diedit
///
/// Harus berada di bawah `BlocProvider<MosqueBloc>` (pakai BlocProvider.value).
class MosqueFormPage extends StatefulWidget {
  final MosqueModel? initialMosque;
  final MosqueModel? existingMosque;

  const MosqueFormPage({super.key, this.initialMosque, this.existingMosque});

  @override
  State<MosqueFormPage> createState() => _MosqueFormPageState();
}

class _MosqueFormPageState extends State<MosqueFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameArController;
  late final TextEditingController _nameIdController;
  late final TextEditingController _nameEnController;
  late final TextEditingController _descriptionIdController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _countryController;
  late final TextEditingController _navigationUrlController;

  late bool _womenPrayerArea;
  late bool _ablutionFacility;
  late bool _isActive;
  bool _isSaving = false;

  bool get _isEditing => widget.existingMosque != null;

  @override
  void initState() {
    super.initState();
    final m = widget.existingMosque ?? widget.initialMosque;

    _nameArController = TextEditingController(text: m?.nameAr);
    _nameIdController = TextEditingController(text: m?.nameId);
    _nameEnController = TextEditingController(text: m?.nameEn);
    _descriptionIdController = TextEditingController(text: m?.descriptionId);
    _addressController = TextEditingController(text: m?.address);
    _cityController = TextEditingController(text: m?.city);
    _provinceController = TextEditingController(text: m?.province);
    _countryController = TextEditingController(text: m?.country ?? 'Indonesia');
    _navigationUrlController = TextEditingController(text: m?.navigationUrl);

    _womenPrayerArea = m?.womenPrayerArea ?? false;
    _ablutionFacility = m?.ablutionFacility ?? false;
    _isActive = m?.isActive ?? true;
  }

  @override
  void dispose() {
    for (final c in [
      _nameArController,
      _nameIdController,
      _nameEnController,
      _descriptionIdController,
      _addressController,
      _cityController,
      _provinceController,
      _countryController,
      _navigationUrlController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _nullIfEmpty(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final source = widget.existingMosque;
    final mosque = MosqueModel(
      id: source?.id,
      nameAr: _nameArController.text.trim(),
      nameId: _nullIfEmpty(_nameIdController),
      nameEn: _nullIfEmpty(_nameEnController),
      descriptionId: _nullIfEmpty(_descriptionIdController),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      province: _nullIfEmpty(_provinceController),
      country: _countryController.text.trim(),
      qiblaDirectionDeg: source?.qiblaDirectionDeg,
      womenPrayerArea: _womenPrayerArea,
      ablutionFacility: _ablutionFacility,
      navigationUrl: _nullIfEmpty(_navigationUrlController),
      isActive: _isActive,
    );

    setState(() => _isSaving = true);
    final bloc = context.read<MosqueBloc>();
    if (_isEditing && source?.id != null) {
      bloc.add(UpdateMosqueEvent(id: source!.id!, mosque: mosque));
    } else {
      bloc.add(AddMosqueEvent(mosque));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MosqueBloc, MosqueState>(
      listener: (context, state) {
        if (!_isSaving) return;
        if (state is MosqueActionSuccess) {
          Navigator.pop(context, true);
        } else if (state is MosqueError) {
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
          title: Text(_isEditing ? 'Edit Masjid' : 'Simpan Masjid'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle('Nama masjid'),
              const SizedBox(height: 12),
              _field(_nameArController, 'Nama (Arab) *', Icons.translate,
                  validator: _required),
              _field(_nameIdController, 'Nama (Indonesia)', Icons.mosque_outlined),
              _field(_nameEnController, 'Nama (Inggris)', Icons.language),
              const SizedBox(height: 10),
              _sectionTitle('Lokasi'),
              const SizedBox(height: 12),
              _field(_addressController, 'Alamat *', Icons.place_outlined,
                  validator: _required),
              _field(_cityController, 'Kota *', Icons.location_city_outlined,
                  validator: _required),
              _field(_provinceController, 'Provinsi', Icons.map_outlined),
              _field(_countryController, 'Negara *', Icons.public_outlined,
                  validator: _required),
              _field(_navigationUrlController, 'Link navigasi (opsional)',
                  Icons.directions_outlined),
              const SizedBox(height: 10),
              _sectionTitle('Keterangan'),
              const SizedBox(height: 12),
              _field(_descriptionIdController, 'Deskripsi (opsional)',
                  Icons.notes_outlined,
                  maxLines: 3, minLines: 1),
              const SizedBox(height: 10),
              _sectionTitle('Fasilitas'),
              const SizedBox(height: 12),
              _switchTile(
                'Area sholat wanita',
                _womenPrayerArea,
                (v) => setState(() => _womenPrayerArea = v),
              ),
              _switchTile(
                'Tempat wudhu',
                _ablutionFacility,
                (v) => setState(() => _ablutionFacility = v),
              ),
              _switchTile(
                'Aktif (tampil ke pengguna)',
                _isActive,
                (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                text: _isEditing ? 'Simpan Perubahan' : 'Tambah Masjid',
                icon: Icons.check,
                isLoading: _isSaving,
                // Tahan klik ganda saat proses simpan
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int minLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: CustomTextField(
        controller: controller,
        hintText: hint,
        prefixIcon: icon,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        minLines: minLines,
      ),
    );
  }

  Widget _switchTile(String title, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SwitchListTile(
          title: Text(title, style: const TextStyle(fontSize: 14)),
          value: value,
          activeThumbColor: AppColors.darkOlive,
          onChanged: onChanged,
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bagian ini wajib diisi';
    return null;
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.darkOlive,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
