import 'dart:io';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/ui/destination/location_picker_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class DestinationTypeOption {
  final String value;
  final String label;

  const DestinationTypeOption({required this.value, required this.label});
}

class DestinationFormPage extends StatefulWidget {
  final DestinationModel? destination;
  const DestinationFormPage({super.key, this.destination});

  @override
  State<DestinationFormPage> createState() => _DestinationFormPageState();
}

class _DestinationFormPageState extends State<DestinationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameIdController;
  late TextEditingController _descIdController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _provinceController;
  late TextEditingController _countryController;
  late TextEditingController _priceController;

  static const List<DestinationTypeOption> _destinationTypes = [
    DestinationTypeOption(
      value: 'destination',
      label: 'Destinasi Umum / Destination',
    ),
    DestinationTypeOption(value: 'attraction', label: 'Wisata / Attraction'),
    DestinationTypeOption(
      value: 'cultural',
      label: 'Budaya & Sejarah / Cultural',
    ),
    DestinationTypeOption(value: 'nature', label: 'Alam / Nature'),
    DestinationTypeOption(value: 'religious', label: 'Religi / Religious'),
    DestinationTypeOption(value: 'shopping', label: 'Belanja / Shopping'),
    DestinationTypeOption(value: 'culinary', label: 'Kuliner / Culinary'),
  ];

  static const List<String> _operationalDaysOptions = [
    'Setiap Hari',
    'Senin - Minggu',
    'Senin - Jumat',
    'Sabtu - Minggu',
  ];

  String _selectedType = 'attraction';
  double? _latitude;
  double? _longitude;

  bool _is24Hours = true;
  String _selectedDays = 'Setiap Hari';
  TimeOfDay _openTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 17, minute: 0);

  bool _isActive = true;
  bool _isFeatured = false;
  bool _isTranslating = false;
  File? _imageFile;

  bool get isEditMode => widget.destination != null;

  @override
  void initState() {
    super.initState();
    final dest = widget.destination;

    _nameIdController = TextEditingController(text: dest?.nameId ?? '');
    _descIdController = TextEditingController(text: dest?.descriptionId ?? '');
    _addressController = TextEditingController(text: dest?.address ?? '');
    _cityController = TextEditingController(text: dest?.city ?? 'Yogyakarta');
    _provinceController = TextEditingController(
      text: dest?.province ?? 'Daerah Istimewa Yogyakarta',
    );
    _countryController = TextEditingController(
      text: dest?.country ?? 'Indonesia',
    );

    final initialPrice = dest != null && dest.ticketPrice > 0
        ? CurrencyHelper.formatThousands(dest.ticketPrice.toStringAsFixed(0))
        : '';
    _priceController = TextEditingController(text: initialPrice);

    if (dest != null) {
      _latitude = dest.latitude;
      _longitude = dest.longitude;
      _isActive = dest.isActive;
      _isFeatured = dest.isFeatured;

      final existingType = dest.destinationType.trim().toLowerCase();
      if (_destinationTypes.any((t) => t.value == existingType)) {
        _selectedType = existingType;
      }

      _initOpeningHoursFromData(dest.openingHours);
    }
  }

  void _initOpeningHoursFromData(Map<String, dynamic> hours) {
    if (hours.isEmpty) {
      _is24Hours = true;
      return;
    }

    final status = (hours['status'] ?? '').toString().toLowerCase();
    final is24 = hours['is_24_hours'] == true || status.contains('24');

    if (is24) {
      _is24Hours = true;
    } else {
      _is24Hours = false;
      final days = hours['days']?.toString();
      if (days != null && _operationalDaysOptions.contains(days)) {
        _selectedDays = days;
      }
      _openTime = _parseTime(hours['open']?.toString()) ?? _openTime;
      _closeTime = _parseTime(hours['close']?.toString()) ?? _closeTime;
    }
  }

  TimeOfDay? _parseTime(String? raw) {
    if (raw == null || !raw.contains(':')) return null;
    final parts = raw.split(':');
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Map<String, dynamic> _buildOpeningHoursPayload() {
    if (_is24Hours) {
      return {
        'is_24_hours': true,
        'status': '24 Jam',
      };
    }

    final openStr = _formatTimeOfDay(_openTime);
    final closeStr = _formatTimeOfDay(_closeTime);
    return {
      'is_24_hours': false,
      'days': _selectedDays,
      'open': openStr,
      'close': closeStr,
      'status': '$_selectedDays ($openStr - $closeStr)',
    };
  }

  @override
  void dispose() {
    _nameIdController.dispose();
    _descIdController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _countryController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.push<PickedLocationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initialLatitude: _latitude,
          initialLongitude: _longitude,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        if (result.address.isNotEmpty) {
          _addressController.text = result.address;
        }
        if (result.city.isNotEmpty) {
          _cityController.text = result.city;
        }
        if (result.province.isNotEmpty) {
          _provinceController.text = result.province;
        }
        if (result.country.isNotEmpty) {
          _countryController.text = result.country;
        }
      });
    }
  }

  Future<void> _selectTime({required bool isOpenTime}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpenTime ? _openTime : _closeTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isOpenTime) {
          _openTime = picked;
        } else {
          _closeTime = picked;
        }
      });
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isTranslating = true);

    final nameId = _nameIdController.text.trim();
    final descId = _descIdController.text.trim();
    final address = _addressController.text.trim();
    final province = _provinceController.text.trim();

    try {
      final List<String> results = await Future.wait<String>([
        LocalizationHelperService.translateFromId(nameId, 'ar'),
        LocalizationHelperService.translateFromId(nameId, 'en'),
        descId.isNotEmpty
            ? LocalizationHelperService.translateFromId(descId, 'ar')
            : Future<String>.value(''),
        descId.isNotEmpty
            ? LocalizationHelperService.translateFromId(descId, 'en')
            : Future<String>.value(''),
      ]);

      if (!mounted) return;
      setState(() => _isTranslating = false);

      final parsedPrice = CurrencyHelper.parseRupiah(_priceController.text);
      final hasCoords = _latitude != null && _longitude != null;
      final osmUrl = hasCoords
          ? 'https://www.openstreetmap.org/?mlat=$_latitude&mlon=$_longitude#map=17/$_latitude/$_longitude'
          : widget.destination?.navigationUrl;

      final newDestination = DestinationModel(
        id: isEditMode ? widget.destination!.id : '',
        nameAr: results[0].isNotEmpty ? results[0] : nameId,
        nameEn: results[1],
        nameId: nameId,
        descriptionAr: results[2].isNotEmpty ? results[2] : null,
        descriptionEn: results[3].isNotEmpty ? results[3] : null,
        descriptionId: descId.isNotEmpty ? descId : null,
        destinationType: _selectedType,
        address: address.isNotEmpty ? address : null,
        city: _cityController.text.trim(),
        province: province.isNotEmpty ? province : null,
        country: _countryController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        ticketPrice: parsedPrice,
        currency: 'IDR',
        openingHours: _buildOpeningHoursPayload(),
        navigationUrl: osmUrl,
        ratingAvg: isEditMode ? widget.destination!.ratingAvg : 0.0,
        reviewCount: isEditMode ? widget.destination!.reviewCount : 0,
        isActive: _isActive,
        isFeatured: _isFeatured,
      );

      if (isEditMode) {
        context.read<DestinationBloc>().add(
              UpdateDestination(newDestination, imageFile: _imageFile),
            );
      } else {
        context.read<DestinationBloc>().add(
              CreateDestination(newDestination, imageFile: _imageFile),
            );
      }
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  Widget _buildImagePreview() {
    if (_imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.file(
          _imageFile!,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      );
    }

    final existingUrl = widget.destination?.primaryImageUrl;
    if (isEditMode && existingUrl != null && existingUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.network(
          existingUrl,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      );
    }

    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo, size: 40, color: AppColors.darkOlive),
        SizedBox(height: 8),
        Text(
          'Pilih Gambar Destinasi',
          style: TextStyle(
            color: AppColors.darkOlive,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    final hasCoordinates = _latitude != null && _longitude != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lokasi & Alamat',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _openMapPicker,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasCoordinates
                    ? AppColors.mediumBrown
                    : AppColors.darkOlive,
                width: hasCoordinates ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.darkRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.map_outlined,
                    color: AppColors.darkRed,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasCoordinates
                            ? 'Titik Koordinat Dipilih'
                            : 'Pilih Titik Lokasi di OpenStreetMap',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasCoordinates
                            ? 'Lat: ${_latitude!.toStringAsFixed(5)}, Lng: ${_longitude!.toStringAsFixed(5)}'
                            : 'Tap untuk menandai titik peta & isi alamat otomatis',
                        style: TextStyle(
                          fontSize: 12,
                          color: hasCoordinates
                              ? AppColors.mediumBrown
                              : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.darkOlive,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _addressController,
          hintText: 'Alamat Lengkap / Nama Jalan',
          prefixIcon: Icons.signpost_outlined,
          minLines: 1,
          maxLines: 2,
          validator: (val) => val == null || val.trim().isEmpty
              ? 'Alamat jalan tidak boleh kosong'
              : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _cityController,
                hintText: 'Kota / Kabupaten',
                prefixIcon: Icons.location_city,
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Kota wajib diisi'
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: _provinceController,
                hintText: 'Provinsi',
                prefixIcon: Icons.map,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _countryController,
          hintText: 'Negara',
          prefixIcon: Icons.public,
        ),
      ],
    );
  }

  Widget _buildOpeningHoursSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkOlive, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, color: AppColors.darkRed, size: 22),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Jam Operasional',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Switch(
                value: _is24Hours,
                activeColor: AppColors.mediumBrown,
                onChanged: (val) => setState(() => _is24Hours = val),
              ),
              Text(
                _is24Hours ? '24 Jam' : 'Atur Jam',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          if (!_is24Hours) ...[
            const Divider(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedDays,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: 'Hari Operasional',
                labelStyle: const TextStyle(color: AppColors.darkOlive),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: _operationalDaysOptions
                  .map(
                    (day) => DropdownMenuItem(
                      value: day,
                      child: Text(day),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedDays = val);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTime(isOpenTime: true),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.darkOlive),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jam Buka',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTimeOfDay(_openTime),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTime(isOpenTime: false),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.darkOlive),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jam Tutup',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTimeOfDay(_closeTime),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBE5E3),
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Destinasi' : 'Tambah Destinasi',
          style: const TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocConsumer<DestinationBloc, DestinationState>(
        listener: (context, state) {
          if (state is DestinationActionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context);
            context.read<DestinationBloc>().add(
                  FetchDestinations(isRefresh: true),
                );
          } else if (state is DestinationError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is DestinationLoading || _isTranslating;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.darkOlive,
                            width: 1,
                          ),
                        ),
                        child: _buildImagePreview(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _nameIdController,
                    hintText: 'Nama Destinasi',
                    prefixIcon: Icons.landscape,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Nama tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.category,
                        color: AppColors.darkRed,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.darkOlive,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.mediumBrown,
                          width: 2,
                        ),
                      ),
                    ),
                    items: _destinationTypes
                        .map(
                          (type) => DropdownMenuItem<String>(
                            value: type.value,
                            child: Text(type.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedType = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildLocationSection(),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _priceController,
                    hintText: '0 (Kosongkan jika gratis)',
                    prefixIcon: Icons.payments_outlined,
                    prefixText: 'Rp ',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      RupiahInputFormatter(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildOpeningHoursSection(),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descIdController,
                    hintText: 'Deskripsi Destinasi',
                    prefixIcon: Icons.description,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: const Text(
                      'Aktif (Ditampilkan ke User)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    value: _isActive,
                    activeColor: AppColors.mediumBrown,
                    onChanged: (val) => setState(() => _isActive = val),
                  ),
                  SwitchListTile(
                    title: const Text(
                      'Jadikan Destinasi Unggulan (Featured)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    value: _isFeatured,
                    activeColor: AppColors.mediumBrown,
                    onChanged: (val) => setState(() => _isFeatured = val),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    text: isEditMode ? 'Simpan Perubahan' : 'Tambah Destinasi',
                    isLoading: isLoading,
                    icon: isEditMode ? Icons.save : Icons.add,
                    onPressed: _onSubmit,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}