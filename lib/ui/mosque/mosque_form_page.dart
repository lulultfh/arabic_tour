import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_event.dart';
import 'package:arabic_tour/bloc/mosque/mosque_state.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/ui/mosque/mosque_manage_page.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/location_picker_page.dart';
import 'package:latlong2/latlong.dart';

class MosqueFormPage extends StatefulWidget {
  final MosqueModel? initialMosque;
  final MosqueModel? existingMosque;

  const MosqueFormPage({super.key, this.initialMosque, this.existingMosque});

  @override
  State<MosqueFormPage> createState() => _MosqueFormPageState();
}

class _MosqueFormPageState extends State<MosqueFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameIdController;
  late final TextEditingController _descriptionIdController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _countryController;

  /// Titik lokasi masjid. Dari hasil OSM, atau dipilih lewat peta.
  LatLng? _point;
  /// Link navigasi lama (dipakai jika belum ada titik).
  String? _navigationUrl;

  late bool _womenPrayerArea;
  late bool _ablutionFacility;
  late bool _isActive;
  bool _isSaving = false;

  // Nilai awal, untuk mendeteksi apakah ada perubahan saat mode edit.
  late final List<String> _initialTexts;
  late final LatLng? _initialPoint;
  late final bool _initialWomenPrayerArea;
  late final bool _initialAblutionFacility;
  late final bool _initialIsActive;

  bool get _isEditing => widget.existingMosque != null;

  List<TextEditingController> get _textControllers => [
        _nameIdController,
        _descriptionIdController,
        _addressController,
        _cityController,
        _provinceController,
        _countryController,
      ];

  /// Saat edit: true hanya jika ada field yang berbeda dari data awal.
  /// Saat tambah baru: selalu true.
  bool get _hasChanges {
    if (!_isEditing) return true;
    final texts = _textControllers.map((c) => c.text.trim()).toList();
    for (var i = 0; i < texts.length; i++) {
      if (texts[i] != _initialTexts[i]) return true;
    }
    return _point != _initialPoint ||
        _womenPrayerArea != _initialWomenPrayerArea ||
        _ablutionFacility != _initialAblutionFacility ||
        _isActive != _initialIsActive;
  }

  @override
  void initState() {
    super.initState();
    final m = widget.existingMosque ?? widget.initialMosque;

    _nameIdController = TextEditingController(
      text: m?.nameId ?? m?.nameEn ?? m?.nameAr ?? '',
    );
    _descriptionIdController = TextEditingController(text: m?.descriptionId);
    _addressController = TextEditingController(text: m?.address);
    _cityController = TextEditingController(text: m?.city);
    _provinceController = TextEditingController(text: m?.province);
    _countryController = TextEditingController(text: m?.country ?? 'Indonesia');
    _point = m?.point;
    _navigationUrl = m?.navigationUrl;

    _womenPrayerArea = m?.womenPrayerArea ?? false;
    _ablutionFacility = m?.ablutionFacility ?? false;
    _isActive = m?.isActive ?? true;

    _initialTexts = _textControllers.map((c) => c.text.trim()).toList();
    _initialPoint = _point;
    _initialWomenPrayerArea = _womenPrayerArea;
    _initialAblutionFacility = _ablutionFacility;
    _initialIsActive = _isActive;

    // Rebuild tiap teks berubah agar status tombol Simpan ikut diperbarui.
    for (final c in _textControllers) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nameIdController,
      _descriptionIdController,
      _addressController,
      _cityController,
      _provinceController,
      _countryController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _nullIfEmpty(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  String _osmUrl(LatLng p) =>
      'https://www.openstreetmap.org/?mlat=${p.latitude}&mlon=${p.longitude}'
      '#map=17/${p.latitude}/${p.longitude}';

  /// Sama seperti destinasi: isi alamat, kota, provinsi, negara dari titik peta.
  Future<void> _openMapPicker() async {
    final result = await Navigator.push<PickedLocationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initialLatitude: _point?.latitude,
          initialLongitude: _point?.longitude,
        ),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      _point = LatLng(result.latitude, result.longitude);
      if (result.address.isNotEmpty) _addressController.text = result.address;
      if (result.city.isNotEmpty) _cityController.text = result.city;
      if (result.province.isNotEmpty) {
        _provinceController.text = result.province;
      }
      if (result.country.isNotEmpty) _countryController.text = result.country;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final nameId = _nameIdController.text.trim();
    final source = widget.existingMosque;

    // Terjemahan ulang hanya jika nama Indonesia berubah (atau tambah baru).
    String nameEn;
    String nameAr;
    if (source != null &&
        source.nameId?.trim() == nameId &&
        (source.nameEn?.trim().isNotEmpty ?? false) &&
        source.nameAr.trim().isNotEmpty) {
      nameEn = source.nameEn!;
      nameAr = source.nameAr;
    } else {
      final results = await Future.wait([
        LocalizationHelperService.translateFromId(nameId, 'en'),
        LocalizationHelperService.translateFromId(nameId, 'ar'),
      ]);
      nameEn = results[0];
      nameAr = results[1];
    }

    // Deskripsi diterjemahkan seperti nama. Terjemahan lama dipakai jika tidak berubah.
    final descId = _nullIfEmpty(_descriptionIdController);
    String? descEn;
    String? descAr;
    if (descId != null) {
      if (source != null &&
          source.descriptionId?.trim() == descId &&
          (source.descriptionEn?.trim().isNotEmpty ?? false) &&
          (source.descriptionAr?.trim().isNotEmpty ?? false)) {
        descEn = source.descriptionEn;
        descAr = source.descriptionAr;
      } else {
        final results = await Future.wait([
          LocalizationHelperService.translateFromId(descId, 'en'),
          LocalizationHelperService.translateFromId(descId, 'ar'),
        ]);
        descEn = results[0];
        descAr = results[1];
      }
    }

    if (!mounted) return;

    final mosque = MosqueModel(
      id: source?.id,
      nameAr: nameAr,
      nameId: nameId,
      nameEn: nameEn,
      descriptionId: descId,
      descriptionEn: descEn,
      descriptionAr: descAr,
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      province: _nullIfEmpty(_provinceController),
      country: _countryController.text.trim(),
      point: _point,
      qiblaDirectionDeg: source?.qiblaDirectionDeg,
      womenPrayerArea: _womenPrayerArea,
      ablutionFacility: _ablutionFacility,
      // Link OSM dibentuk dari titik peta, seperti destinasi
      navigationUrl: _point != null ? _osmUrl(_point!) : _navigationUrl,
      isActive: _isActive,
    );

    final bloc = context.read<MosqueBloc>();
    if (_isEditing && source?.id != null) {
      bloc.add(UpdateMosqueEvent(id: source!.id!, mosque: mosque));
    } else {
      bloc.add(AddMosqueEvent(mosque));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<MosqueBloc, MosqueState>(
      listener: (context, state) {
        if (!_isSaving) return;
        if (state is MosqueActionSuccess) {
          Navigator.pop(context, true);
        } else if (state is MosqueError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(mosqueMessageText(l10n, state.kind))));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkOlive,
          foregroundColor: AppColors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(_isEditing ? l10n.editMosqueTitle : l10n.addMosque),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle(l10n.mosqueName),
              const SizedBox(height: 12),
              _field(
                _nameIdController,
                l10n.mosqueNameIndonesian,
                Icons.mosque_outlined,
                validator: (value) => _required(value, l10n),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 14),
                child: Text(
                  l10n.mosqueNameTranslationHint,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ),
              const SizedBox(height: 10),
              _sectionTitle(l10n.location),
              const SizedBox(height: 12),
              _field(
                _addressController,
                '${l10n.address} *',
                Icons.place_outlined,
                validator: (value) => _required(value, l10n),
              ),
              _field(
                _cityController,
                '${l10n.city} *',
                Icons.location_city_outlined,
                validator: (value) => _required(value, l10n),
              ),
              _field(_provinceController, l10n.province, Icons.map_outlined),
              _field(
                _countryController,
                '${l10n.countryLabel} *',
                Icons.public_outlined,
                validator: (value) => _required(value, l10n),
              ),
              _buildLocationPicker(l10n),
              const SizedBox(height: 10),
              _sectionTitle(l10n.description),
              const SizedBox(height: 12),
              _field(_descriptionIdController, l10n.mosqueDescriptionOptional,
                  Icons.notes_outlined,
                  maxLines: 3, minLines: 1),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 14),
                child: Text(
                  l10n.mosqueDescriptionTranslationHint,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ),
              const SizedBox(height: 10),
              _sectionTitle(l10n.facilities),
              const SizedBox(height: 12),
              _switchTile(
                l10n.womenPrayerArea,
                _womenPrayerArea,
                (v) => setState(() => _womenPrayerArea = v),
              ),
              _switchTile(
                l10n.ablutionFacility,
                _ablutionFacility,
                (v) => setState(() => _ablutionFacility = v),
              ),
              _switchTile(
                l10n.mosqueActiveVisible,
                _isActive,
                (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                text: _isEditing ? l10n.saveChanges : l10n.addMosque,
                icon: Icons.check,
                isLoading: _isSaving,
                backgroundColor: AppColors.darkOlive,
                // Nonaktif saat sedang menyimpan, atau saat mode edit tanpa perubahan
                onPressed: (_isSaving || !_hasChanges) ? null : () => _save(),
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

  Widget _buildLocationPicker(AppLocalizations l10n) {
    final hasPoint = _point != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: _openMapPicker,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasPoint ? AppColors.mediumBrown : Colors.black12,
              width: hasPoint ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.darkRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.map_outlined, color: AppColors.darkRed),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasPoint
                          ? l10n.selectedLocationPoint
                          : l10n.chooseMosquePoint,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkOlive,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasPoint
                          ? '${_point!.latitude.toStringAsFixed(5)}, '
                              '${_point!.longitude.toStringAsFixed(5)}'
                          : l10n.tapToChooseMosquePoint,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black45),
            ],
          ),
        ),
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

  String? _required(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.fieldRequired;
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
