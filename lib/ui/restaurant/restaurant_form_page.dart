import 'dart:io';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/category_chip.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/restaurant_media_model.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/restaurant_photo_item.dart';
import 'package:arabic_tour/ui/destination/location_picker_page.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class HalalStatusOption {
  final String value;
  final String label;
  final Color activeColor;

  const HalalStatusOption({
    required this.value,
    required this.label,
    required this.activeColor,
  });
}

class PriceRangeOption {
  final String value;
  final String label;

  const PriceRangeOption({
    required this.value,
    required this.label,
  });
}

class RestaurantFormPage extends StatefulWidget {
  final RestaurantModel? restaurant;
  const RestaurantFormPage({super.key, this.restaurant});

  @override
  State<RestaurantFormPage> createState() => _RestaurantFormPageState();
}

class _RestaurantFormPageState extends State<RestaurantFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameIdController;
  late TextEditingController _descIdController;
  late TextEditingController _halalCertController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _provinceController;
  late TextEditingController _countryController;

  static const int _maxPhotos = 8;
  static const Color _softBorder = Color(0xFFD6CEC8);

  static const List<HalalStatusOption> _halalOptions = [
    HalalStatusOption(
      value: 'certified',
      label: 'Tersertifikasi Halal',
      activeColor: Color(0xFF1E8E3E),
    ),
    HalalStatusOption(
      value: 'self_claimed',
      label: 'Klaim Halal',
      activeColor: AppColors.mediumBrown,
    ),
    HalalStatusOption(
      value: 'unknown',
      label: 'Belum Diketahui',
      activeColor: Color(0xFF6B625E),
    ),
  ];

  static const List<String> _operationalDaysOptions = [
    'Setiap Hari',
    'Senin - Minggu',
    'Senin - Jumat',
    'Sabtu - Minggu',
  ];

  static const List<PriceRangeOption> _priceRangeOptions = [
    PriceRangeOption(value: r'$', label: 'Terjangkau (< Rp 25rb)'),
    PriceRangeOption(value: r'$$', label: 'Menengah (Rp 25rb–75rb)'),
    PriceRangeOption(value: r'$$$', label: 'Atas (Rp 75rb–150rb)'),
    PriceRangeOption(value: r'$$$$', label: 'Mewah (> Rp 150rb)'),
  ];

  String? _selectedPriceRange;
  String _selectedHalalStatus = 'certified';
  double? _latitude;
  double? _longitude;

  bool _is24Hours = false;
  String _selectedDays = 'Setiap Hari';
  TimeOfDay _openTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 21, minute: 0);

  bool _isActive = true;
  bool _isFeatured = false;
  bool _isTranslating = false;

  final List<RestaurantPhotoItem> _photos = [];
  final List<RestaurantMediaModel> _removedMedia = [];
  final List<RestaurantMenuItemModel> _menuItems = [];
  final List<String> _removedMenuIds = [];

  bool get isEditMode => widget.restaurant != null;

  @override
  void initState() {
    super.initState();
    final rest = widget.restaurant;

    _nameIdController = TextEditingController(
      text: rest?.nameId ?? rest?.nameAr ?? '',
    );
    _descIdController = TextEditingController(text: rest?.descriptionId ?? '');
    _halalCertController = TextEditingController(
      text: rest?.halalCertificate ?? '',
    );
    _addressController = TextEditingController(text: rest?.address ?? '');
    _cityController = TextEditingController(text: rest?.city ?? 'Yogyakarta');
    _provinceController = TextEditingController(
      text: rest?.province ?? 'Daerah Istimewa Yogyakarta',
    );
    _countryController = TextEditingController(
      text: rest?.country ?? 'Indonesia',
    );

    if (rest != null) {
      _latitude = rest.latitude;
      _longitude = rest.longitude;
      _isActive = rest.isActive;
      _isFeatured = rest.isFeatured;
      _selectedPriceRange =
          RestaurantModel.normalizePriceRange(rest.priceRange);

      final existingHalal =
          RestaurantModel.normalizeHalalStatus(rest.halalStatus);
      if (_halalOptions.any((h) => h.value == existingHalal)) {
        _selectedHalalStatus = existingHalal;
      }

      _initOpeningHoursFromData(rest.openingHours);

      final existingPhotos = rest.media
          .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
          .toList()
        ..sort((a, b) {
          if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
          return a.sortOrder.compareTo(b.sortOrder);
        });
      _photos.addAll(existingPhotos.map(RestaurantPhotoItem.remote));
      _menuItems.addAll(rest.menuItems);
    }
  }

  void _initOpeningHoursFromData(Map<String, dynamic> hours) {
    if (hours.isEmpty) {
      _is24Hours = false;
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
      return {'is_24_hours': true, 'status': '24 Jam'};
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
    _halalCertController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final remaining = _maxPhotos - _photos.length;
    if (remaining <= 0) return;

    final picked = await ImagePicker().pickMultiImage(
      imageQuality: 70,
      maxWidth: 1600,
    );
    if (picked.isEmpty || !mounted) return;

    setState(() {
      _photos.addAll(
        picked
            .take(remaining)
            .map((x) => RestaurantPhotoItem.local(File(x.path))),
      );
    });

    if (picked.length > remaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal $_maxPhotos foto per restoran')),
      );
    }
  }

  void _removePhoto(int index) {
    final item = _photos[index];
    setState(() {
      _photos.removeAt(index);
      if (item.media != null) _removedMedia.add(item.media!);
    });
  }

  void _makeCover(int index) {
    if (index == 0) return;
    setState(() {
      final item = _photos.removeAt(index);
      _photos.insert(0, item);
    });
  }

  Future<void> _openMenuListPage() async {
    final draftRestaurant = RestaurantModel(
      id: widget.restaurant?.id ?? '',
      nameAr: _nameIdController.text.trim(),
      nameId: _nameIdController.text.trim(),
      descriptionId: _descIdController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      province: _provinceController.text.trim(),
      country: _countryController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      halalStatus: _selectedHalalStatus,
      halalCertificate: _halalCertController.text.trim(),
      priceRange: _selectedPriceRange,
      openingHours: _buildOpeningHoursPayload(),
      isActive: _isActive,
      isFeatured: _isFeatured,
      menuItems: List.of(_menuItems),
    );

    final result = await Navigator.push<
        (List<RestaurantMenuItemModel>, List<String>)>(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantMenuListPage(
          restaurant: draftRestaurant,
          isAdminMode: true,
          isFormDraftMode: true,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _menuItems
          ..clear()
          ..addAll(result.$1);
        _removedMenuIds.addAll(result.$2);
      });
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
        if (result.address.isNotEmpty) _addressController.text = result.address;
        if (result.city.isNotEmpty) _cityController.text = result.city;
        if (result.province.isNotEmpty) {
          _provinceController.text = result.province;
        }
        if (result.country.isNotEmpty) _countryController.text = result.country;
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

    if (_photos.isEmpty && !isEditMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan minimal 1 foto restoran')),
      );
      return;
    }

    if (isEditMode) {
      final confirmed = await CustomAlertDialog.showConfirmDialog(
        context: context,
        title: 'Simpan Perubahan',
        content: 'Apakah Anda yakin ingin mengubah data restoran ini?',
        confirmText: 'Ya, Ubah',
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _isTranslating = true);

    final nameId = _nameIdController.text.trim();
    final descId = _descIdController.text.trim();
    final cert = _halalCertController.text.trim();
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

      final hasCoords = _latitude != null && _longitude != null;
      final osmUrl = hasCoords
          ? 'https://www.openstreetmap.org/?mlat=$_latitude&mlon=$_longitude#map=17/$_latitude/$_longitude'
          : widget.restaurant?.navigationUrl;

      final newRestaurant = RestaurantModel(
        id: isEditMode ? widget.restaurant!.id : '',
        nameAr: results[0].isNotEmpty ? results[0] : nameId,
        nameEn: results[1],
        nameId: nameId,
        descriptionAr: results[2].isNotEmpty ? results[2] : null,
        descriptionEn: results[3].isNotEmpty ? results[3] : null,
        descriptionId: descId.isNotEmpty ? descId : null,
        address: address.isNotEmpty ? address : null,
        city: _cityController.text.trim(),
        province: province.isNotEmpty ? province : null,
        country: _countryController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        halalStatus: _selectedHalalStatus,
        halalCertificate: cert.isNotEmpty ? cert : null,
        priceRange: _selectedPriceRange,
        openingHours: _buildOpeningHoursPayload(),
        navigationUrl: osmUrl,
        ratingAvg: isEditMode ? widget.restaurant!.ratingAvg : 0.0,
        reviewCount: isEditMode ? widget.restaurant!.reviewCount : 0,
        isActive: _isActive,
        isFeatured: _isFeatured,
        menuItems: List.of(_menuItems),
      );

      if (isEditMode) {
        context.read<RestaurantBloc>().add(
              UpdateRestaurant(
                newRestaurant,
                photos: List.of(_photos),
                removedMedia: List.of(_removedMedia),
                removedMenuIds: List.of(_removedMenuIds),
              ),
            );
      } else {
        context.read<RestaurantBloc>().add(
              CreateRestaurant(
                newRestaurant,
                photos: List.of(_photos),
              ),
            );
      }
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    if (_photos.isEmpty) {
      return GestureDetector(
        onTap: _pickImages,
        child: Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _softBorder),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 36,
                color: AppColors.darkRed,
              ),
              SizedBox(height: 8),
              Text(
                'Pilih Foto Restoran',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Bisa memilih beberapa foto sekaligus (maks. $_maxPhotos)',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    final canAdd = _photos.length < _maxPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _photos.length + (canAdd ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) =>
                i == _photos.length ? _buildAddTile() : _buildPhotoTile(i),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${_photos.length}/$_maxPhotos foto · Foto pertama menjadi sampul. Ketuk foto lain untuk menjadikannya sampul.',
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildAddTile() {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _softBorder),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, color: AppColors.darkRed),
            SizedBox(height: 4),
            Text(
              'Tambah',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoTile(int index) {
    final item = _photos[index];
    final isCover = index == 0;

    return GestureDetector(
      onTap: () => _makeCover(index),
      child: Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCover ? AppColors.mediumBrown : _softBorder,
            width: isCover ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              item.isLocal
                  ? Image.file(item.file!, fit: BoxFit.cover, cacheWidth: 300)
                  : Image.network(
                      item.url!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: Colors.black12),
                    ),
              if (isCover)
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mediumBrown,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Sampul',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => _removePhoto(index),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHalalStatusChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Status Halal'),
        GlassCategoryChips(
          padding: EdgeInsets.zero,
          items: _halalOptions
              .map(
                (opt) => GlassChipItem(
                  label: opt.label,
                  isSelected: _selectedHalalStatus == opt.value,
                  activeColor: opt.activeColor,
                  onTap: () => setState(() => _selectedHalalStatus = opt.value),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildPriceRangeChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Kategori Harga per Orang (Opsional)'),
        GlassCategoryChips(
          padding: EdgeInsets.zero,
          items: _priceRangeOptions
              .map(
                (opt) => GlassChipItem(
                  label: opt.label,
                  isSelected: _selectedPriceRange == opt.value,
                  activeColor: AppColors.mediumBrown,
                  onTap: () {
                    setState(() {
                      _selectedPriceRange =
                          _selectedPriceRange == opt.value ? null : opt.value;
                    });
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildMenuNavigationSection() {
    final hasMenus = _menuItems.isNotEmpty;
    final previewNames =
        _menuItems.take(3).map((m) => m.localizedName('id')).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Daftar Menu Restoran'),
        InkWell(
          onTap: _openMenuListPage,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasMenus ? AppColors.mediumBrown : _softBorder,
                width: hasMenus ? 1.5 : 1,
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
                    Icons.restaurant_menu_rounded,
                    color: AppColors.darkRed,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasMenus
                            ? '${_menuItems.length} Menu Ditambahkan'
                            : 'Tambah & Kelola Menu Restoran',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasMenus
                            ? previewNames
                            : 'Tap untuk membuka halaman daftar & pengisian menu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: hasMenus
                              ? AppColors.mediumBrown
                              : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.darkOlive),
              ],
            ),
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
        _sectionTitle('Lokasi & Alamat'),
        InkWell(
          onTap: _openMapPicker,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasCoordinates ? AppColors.mediumBrown : _softBorder,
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
                const Icon(Icons.chevron_right, color: AppColors.darkOlive),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _addressController,
          hintText: 'Alamat Lengkap / Nama Jalan',
          prefixIcon: Icons.signpost_outlined,
          borderColor: _softBorder,
          minLines: 1,
          maxLines: 2,
          validator: (val) => val == null || val.trim().isEmpty
              ? 'Alamat jalan tidak boleh kosong'
              : null,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _cityController,
          hintText: 'Kota / Kabupaten',
          prefixIcon: Icons.location_city,
          borderColor: _softBorder,
          validator: (val) =>
              val == null || val.trim().isEmpty ? 'Kota wajib diisi' : null,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _provinceController,
          hintText: 'Provinsi',
          prefixIcon: Icons.map,
          borderColor: _softBorder,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _countryController,
          hintText: 'Negara',
          prefixIcon: Icons.public,
          borderColor: _softBorder,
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
        border: Border.all(color: _softBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, color: AppColors.darkRed, size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Jam Operasional',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: 'Hari Operasional',
                labelStyle: const TextStyle(color: AppColors.darkOlive),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _softBorder),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: _operationalDaysOptions
                  .map((day) => DropdownMenuItem(value: day, child: Text(day)))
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
                        border: Border.all(color: _softBorder),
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
                              fontSize: 15,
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
                        border: Border.all(color: _softBorder),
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
                              fontSize: 15,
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

  Widget _buildSettingsCard() {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _softBorder),
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text(
              'Tampilkan ke pengguna',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: const Text(
              'Matikan untuk menyembunyikan restoran sementara',
              style: TextStyle(fontSize: 12),
            ),
            value: _isActive,
            activeColor: AppColors.mediumBrown,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text(
              'Restoran unggulan',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: const Text(
              'Muncul lebih dulu di bagian atas daftar',
              style: TextStyle(fontSize: 12),
            ),
            value: _isFeatured,
            activeColor: AppColors.mediumBrown,
            onChanged: (v) => setState(() => _isFeatured = v),
          ),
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
          isEditMode ? 'Edit Restoran' : 'Tambah Restoran',
          style: const TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocConsumer<RestaurantBloc, RestaurantState>(
        listener: (context, state) {
          if (state is RestaurantActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<RestaurantBloc>().add(
                  FetchRestaurants(isRefresh: true),
                );
            Navigator.pop(context, true);
          } else if (state is RestaurantError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is RestaurantLoading || _isTranslating;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Foto Restoran'),
                  _buildPhotoSection(),
                  const SizedBox(height: 24),

                  _sectionTitle('Informasi Dasar'),
                  CustomTextField(
                    controller: _nameIdController,
                    hintText: 'Nama Restoran',
                    prefixIcon: Icons.restaurant,
                    borderColor: _softBorder,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Nama restoran tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildHalalStatusChips(),
                  if (_selectedHalalStatus == 'certified') ...[
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _halalCertController,
                      hintText: 'Nomor Sertifikat Halal MUI / BPJPH (Opsional)',
                      prefixIcon: Icons.verified_outlined,
                      borderColor: _softBorder,
                    ),
                  ],
                  const SizedBox(height: 16),
                  _fieldLabel('Deskripsi'),
                  CustomTextField(
                    controller: _descIdController,
                    hintText: 'Ceritakan menu andalan & suasana restoran...',
                    borderColor: _softBorder,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 24),

                  _buildMenuNavigationSection(),
                  const SizedBox(height: 24),

                  _buildLocationSection(),
                  const SizedBox(height: 24),

                  _sectionTitle('Kisaran Harga & Jam Buka'),
                  _buildPriceRangeChips(),
                  const SizedBox(height: 12),
                  _buildOpeningHoursSection(),
                  const SizedBox(height: 24),

                  _sectionTitle('Pengaturan'),
                  _buildSettingsCard(),
                  const SizedBox(height: 28),

                  PrimaryButton(
                    text: isEditMode ? 'Simpan Perubahan' : 'Tambah Restoran',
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