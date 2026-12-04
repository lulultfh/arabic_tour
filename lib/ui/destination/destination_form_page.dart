import 'dart:io';

import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/destination_media_model.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/destination_photo_item.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/location_picker_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class DestinationTypeOption {
  final String value;
  final String Function(AppLocalizations l10n) labelBuilder;

  const DestinationTypeOption({
    required this.value,
    required this.labelBuilder,
  });
}

class OperationalDayOption {
  final String value;
  final String Function(AppLocalizations l10n) labelBuilder;

  const OperationalDayOption({
    required this.value,
    required this.labelBuilder,
  });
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

  static const int _maxPhotos = 8;
  static const Color _softBorder = AppColors.softBorder;

  static final List<DestinationTypeOption> _destinationTypes = [
    DestinationTypeOption(
      value: 'destination',
      labelBuilder: (l10n) => l10n.typeGeneralDestination,
    ),
    DestinationTypeOption(
      value: 'attraction',
      labelBuilder: (l10n) => l10n.typeAttraction,
    ),
    DestinationTypeOption(
      value: 'cultural',
      labelBuilder: (l10n) => l10n.typeCultural,
    ),
    DestinationTypeOption(
      value: 'nature',
      labelBuilder: (l10n) => l10n.typeNature,
    ),
    DestinationTypeOption(
      value: 'religious',
      labelBuilder: (l10n) => l10n.typeReligious,
    ),
    DestinationTypeOption(
      value: 'shopping',
      labelBuilder: (l10n) => l10n.typeShopping,
    ),
    DestinationTypeOption(
      value: 'culinary',
      labelBuilder: (l10n) => l10n.typeCulinary,
    ),
  ];

  static final List<OperationalDayOption> _operationalDaysOptions = [
    OperationalDayOption(
      value: 'Setiap Hari',
      labelBuilder: (l10n) => l10n.everyDay,
    ),
    OperationalDayOption(
      value: 'Senin - Minggu',
      labelBuilder: (l10n) => l10n.mondayToSunday,
    ),
    OperationalDayOption(
      value: 'Senin - Jumat',
      labelBuilder: (l10n) => l10n.mondayToFriday,
    ),
    OperationalDayOption(
      value: 'Sabtu - Minggu',
      labelBuilder: (l10n) => l10n.saturdayToSunday,
    ),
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

  final List<DestinationPhotoItem> _photos = [];
  final List<DestinationMediaModel> _removedMedia = [];

  bool get isEditMode => widget.destination != null;

  @override
  void initState() {
    super.initState();
    final dest = widget.destination;

    _nameIdController = TextEditingController(
      text: dest?.nameId ?? dest?.nameAr ?? '',
    );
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

      final existingPhotos = dest.media
          .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
          .toList()
        ..sort((a, b) {
          if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
          return a.sortOrder.compareTo(b.sortOrder);
        });
      _photos.addAll(existingPhotos.map(DestinationPhotoItem.remote));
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
      if (days != null &&
          _operationalDaysOptions.any((opt) => opt.value == days)) {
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
    _addressController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _countryController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final remaining = _maxPhotos - _photos.length;
    if (remaining <= 0) return;

    final l10n = AppLocalizations.of(context)!;
    final picked = await ImagePicker().pickMultiImage(
      imageQuality: 70,
      maxWidth: 1600,
    );
    if (picked.isEmpty || !mounted) return;

    setState(() {
      _photos.addAll(
        picked
            .take(remaining)
            .map((x) => DestinationPhotoItem.local(File(x.path))),
      );
    });

    if (picked.length > remaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maxPhotosReached(_maxPhotos))),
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

    final l10n = AppLocalizations.of(context)!;

    if (_photos.isEmpty && !isEditMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.minOneDestinationPhoto)),
      );
      return;
    }

    if (isEditMode) {
      final confirmed = await CustomAlertDialog.showConfirmDialog(
        context: context,
        title: l10n.confirmSaveChangesTitle,
        content: l10n.confirmUpdateDestinationContent,
        confirmText: l10n.confirmYesUpdate,
      );
      if (confirmed != true || !mounted) return;
    }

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
              UpdateDestination(
                newDestination,
                photos: List.of(_photos),
                removedMedia: List.of(_removedMedia),
              ),
            );
      } else {
        context.read<DestinationBloc>().add(
              CreateDestination(
                newDestination,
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
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(color: Colors.black54),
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
        style: AppTextStyles.bodySmall.copyWith(
          fontWeight: FontWeight.w600,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildPhotoSection(AppLocalizations l10n) {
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_photo_alternate_outlined,
                size: 36,
                color: AppColors.error,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.chooseDestinationPhotos,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.pickMultiplePhotosHint(_maxPhotos),
                style: AppTextStyles.bodySmall.copyWith(color: Colors.black54),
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
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => i == _photos.length
                ? _buildAddTile(l10n)
                : _buildPhotoTile(i, l10n),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.photoCoverCounterHint(_photos.length, _maxPhotos),
          style: AppTextStyles.bodySmall.copyWith(color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildAddTile(AppLocalizations l10n) {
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.error,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.addPhoto,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoTile(int index, AppLocalizations l10n) {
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
            color: isCover ? AppColors.forestGreen : _softBorder,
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
                      errorBuilder: (_, _, _) =>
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
                      color: AppColors.forestGreen,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      l10n.cover,
                      style: AppTextStyles.bodySmall.copyWith(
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
                      color: Colors.black.withValues(alpha: 0.6),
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

  Widget _buildTypeChips(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(l10n.category),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _destinationTypes.map((t) {
            final selected = _selectedType == t.value;
            return ChoiceChip(
              label: Text(t.labelBuilder(l10n)),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => setState(() => _selectedType = t.value),
              selectedColor: AppColors.forestGreen,
              backgroundColor: Colors.white,
              labelStyle: AppTextStyles.bodyLarge.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : Colors.black87,
                height: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: BorderSide(
                  color: selected ? AppColors.forestGreen : _softBorder,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLocationSection(AppLocalizations l10n) {
    final hasCoordinates = _latitude != null && _longitude != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.locationAndAddress),
        InkWell(
          onTap: _openMapPicker,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasCoordinates ? AppColors.forestGreen : _softBorder,
                width: hasCoordinates ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.map_outlined,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasCoordinates
                            ? l10n.coordinatesSelected
                            : l10n.pickOnOpenStreetMap,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasCoordinates
                            ? l10n.coordinatesLatLng(
                                _latitude!.toStringAsFixed(5),
                                _longitude!.toStringAsFixed(5),
                              )
                            : l10n.tapMapToFillAddressHint,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: hasCoordinates
                              ? AppColors.forestGreen
                              : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.forestGreen),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _addressController,
          hintText: l10n.address,
          prefixIcon: Icons.signpost_outlined,
          borderColor: _softBorder,
          minLines: 1,
          maxLines: 2,
          validator: (val) => val == null || val.trim().isEmpty
              ? l10n.streetAddressRequired
              : null,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _cityController,
          hintText: l10n.city,
          prefixIcon: Icons.location_city,
          borderColor: _softBorder,
          validator: (val) =>
              val == null || val.trim().isEmpty ? l10n.requiredField : null,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _provinceController,
          hintText: l10n.province,
          prefixIcon: Icons.map,
          borderColor: _softBorder,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _countryController,
          hintText: l10n.city,
          prefixIcon: Icons.public,
          borderColor: _softBorder,
        ),
      ],
    );
  }

  Widget _buildOpeningHoursSection(AppLocalizations l10n) {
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
              const Icon(
                Icons.access_time,
                color: AppColors.forestGreen,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.openingHours,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              Switch(
                value: _is24Hours,
                activeTrackColor: AppColors.forestGreen,
                onChanged: (val) => setState(() => _is24Hours = val),
              ),
              Text(
                _is24Hours ? l10n.hours24 : l10n.setHours,
                style: AppTextStyles.bodyLarge.copyWith(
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
              initialValue: _selectedDays,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                labelText: l10n.operationalDays,
                labelStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.forestGreen,
                ),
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
                  .map(
                    (opt) => DropdownMenuItem(
                      value: opt.value,
                      child: Text(opt.labelBuilder(l10n)),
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
                        border: Border.all(color: _softBorder),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.openTime,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTimeOfDay(_openTime),
                            style: AppTextStyles.titleMedium.copyWith(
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
                          Text(
                            l10n.closeTime,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTimeOfDay(_closeTime),
                            style: AppTextStyles.titleMedium.copyWith(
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

  Widget _buildSettingsCard(AppLocalizations l10n) {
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
            title: Text(
              l10n.showToUsers,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            subtitle: Text(
              l10n.hideTemporarilySubtitle,
              style: AppTextStyles.bodySmall.copyWith(color: Colors.black54),
            ),
            value: _isActive,
            activeTrackColor: AppColors.forestGreen,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(
              l10n.featuredDestination,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            subtitle: Text(
              l10n.featuredSubtitle,
              style: AppTextStyles.bodySmall.copyWith(color: Colors.black54),
            ),
            value: _isFeatured,
            activeTrackColor: AppColors.forestGreen,
            onChanged: (v) => setState(() => _isFeatured = v),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        title: Text(
          isEditMode ? l10n.editDestination : l10n.addDestination,
          style: AppTextStyles.titleMedium.copyWith(color: Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocConsumer<DestinationBloc, DestinationState>(
        listener: (context, state) {
          if (state is DestinationActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<DestinationBloc>().add(
                  FetchDestinations(isRefresh: true),
                );
            Navigator.pop(context, true);
          } else if (state is DestinationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppErrorMessage.from(state.error, l10n))),
            );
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
                  _sectionTitle(l10n.destinationPhotos),
                  _buildPhotoSection(l10n),
                  const SizedBox(height: 24),

                  _sectionTitle(l10n.basicInformation),
                  CustomTextField(
                    controller: _nameIdController,
                    hintText: l10n.destinationName,
                    prefixIcon: Icons.landscape,
                    borderColor: _softBorder,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? l10n.nameRequired
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTypeChips(l10n),
                  const SizedBox(height: 16),
                  _fieldLabel(l10n.description),
                  CustomTextField(
                    controller: _descIdController,
                    hintText: l10n.describeDestinationHint,
                    borderColor: _softBorder,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 24),

                  _buildLocationSection(l10n),
                  const SizedBox(height: 24),

                  _sectionTitle(l10n.ticketsAndOpeningHours),
                  _fieldLabel(l10n.entranceTicketPriceIdr),
                  CustomTextField(
                    controller: _priceController,
                    hintText: l10n.ticketFreeHint,
                    prefixIcon: Icons.payments_outlined,
                    prefixText: 'Rp ',
                    borderColor: _softBorder,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      RupiahInputFormatter(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildOpeningHoursSection(l10n),
                  const SizedBox(height: 24),

                  _sectionTitle(l10n.settings),
                  _buildSettingsCard(l10n),
                  const SizedBox(height: 28),

                  PrimaryButton(
                    text: isEditMode ? l10n.saveChanges : l10n.addDestination,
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