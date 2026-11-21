import 'dart:io';

import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _PhotoItem {
  final String? networkUrl;
  final XFile? localFile;

  const _PhotoItem.network(String url)
      : networkUrl = url,
        localFile = null;

  const _PhotoItem.local(XFile file)
      : networkUrl = null,
        localFile = file;

  bool get isLocal => localFile != null;
}

class HotelFormScreen extends StatefulWidget {
  final HotelModel? existingHotel;
  final void Function(HotelModel hotel)? onPickLocationOnMap;
  final String storageBucket;

  const HotelFormScreen({
    super.key,
    this.existingHotel,
    this.onPickLocationOnMap,
    this.storageBucket = 'hotel-image',
  });

  @override
  State<HotelFormScreen> createState() => _HotelFormScreenState();
}

class _HotelFormScreenState extends State<HotelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  static const Color _bgColor = Color(0xFFF6F7F4);
  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _darkButton = Color(0xFF112119);
  static const Color _softSage = Color(0xFFD7E4DA);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  late final String _currentLang;
  bool _isSubmitting = false;

  // --- Satu controller per field (otomatis diterjemahkan ke ar, en, id saat save) ---
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _familyRoomDescController;
  late final TextEditingController _halalBreakfastDescController;

  // --- Controllers non-bahasa ---
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _addressController;
  late final TextEditingController _prayerFacilitiesController;
  late final TextEditingController _qiblaDirectionController;
  late final TextEditingController _priceRangeController;
  late final TextEditingController _navigationUrlController;

  // --- State foto & opsi ---
  late final List<_PhotoItem> _photos;
  int _coverPhotoIndex = 0;
  late bool _familyRoomAvailable;
  late bool _halalBreakfast;
  late bool _isFeatured;
  late bool _isActive;

  bool get _isEditMode => widget.existingHotel != null;

  @override
  void initState() {
    super.initState();

    _currentLang =
        context.read<LanguageBloc>().state.locale.languageCode.toLowerCase();

    final hotel = widget.existingHotel;

    _nameController = TextEditingController(
      text: hotel?.getName(_currentLang) ?? '',
    );
    _categoryController = TextEditingController(
      text: hotel?.getCategory(_currentLang) ?? '',
    );
    _descriptionController = TextEditingController(
      text: hotel?.getDescription(_currentLang) ?? '',
    );
    _familyRoomDescController = TextEditingController(
      text: hotel?.getFamilyRoomDesc(_currentLang) ?? '',
    );
    _halalBreakfastDescController = TextEditingController(
      text: hotel?.getHalalBreakfastDesc(_currentLang) ?? '',
    );

    _cityController = TextEditingController(text: hotel?.city ?? '');
    _provinceController = TextEditingController(text: hotel?.province ?? '');
    _addressController = TextEditingController(text: hotel?.address ?? '');
    _prayerFacilitiesController =
        TextEditingController(text: hotel?.prayerFacilities ?? '');
    _qiblaDirectionController = TextEditingController(
      text: hotel?.qiblaDirectionDeg != null
          ? hotel!.qiblaDirectionDeg!.round().toString()
          : '',
    );

    final initialPriceParsed = CurrencyHelper.parseRupiah(hotel?.priceRange ?? '');
    _priceRangeController = TextEditingController(
      text: initialPriceParsed > 0
          ? CurrencyHelper.formatThousands(initialPriceParsed.toStringAsFixed(0))
          : '',
    );

    _navigationUrlController =
        TextEditingController(text: hotel?.navigationUrl ?? '');

    _latitude = hotel?.latitude;
    _longitude = hotel?.longitude;

    _photos = (hotel?.imageUrls ?? const [])
        .where((url) => url.trim().isNotEmpty)
        .map((url) => _PhotoItem.network(url.trim()))
        .toList();
    _coverPhotoIndex = 0;
    _familyRoomAvailable = hotel?.familyRoomAvailable ?? true;
    _halalBreakfast = hotel?.halalBreakfast ?? true;
    _isFeatured = hotel?.isFeatured ?? false;
    _isActive = hotel?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _familyRoomDescController.dispose();
    _halalBreakfastDescController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _addressController.dispose();
    _prayerFacilitiesController.dispose();
    _qiblaDirectionController.dispose();
    _priceRangeController.dispose();
    _navigationUrlController.dispose();
    super.dispose();
  }

  void _openMapPicker() async {
    if (_isSubmitting) return;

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
        if (_navigationUrlController.text.trim().isEmpty) {
          _navigationUrlController.text =
              'https://www.openstreetmap.org/?mlat=${result.latitude}&mlon=${result.longitude}#map=17/${result.latitude}/${result.longitude}';
        }
      });
    }
  }

  bool _containsArabic(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }

  /// Menerjemahkan input satu field ke 3 bahasa (`id`, `en`, `ar`) menggunakan
  /// `LocalizationHelperService.translateFromId`.
  Future  _translateToAllLanguages(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return {
        'id': null,
        'en': null,
        'ar': null,
      };
    }

    final String idSource;
    if (_containsArabic(trimmed) || _currentLang == 'en') {
      final convertedToId =
          await LocalizationHelperService.translateFromId(trimmed, 'id');
      idSource = convertedToId.trim().isNotEmpty ? convertedToId.trim() : trimmed;
    } else {
      idSource = trimmed;
    }

    final translated = await Future.wait([
      LocalizationHelperService.translateFromId(idSource, 'id'),
      LocalizationHelperService.translateFromId(idSource, 'en'),
      LocalizationHelperService.translateFromId(idSource, 'ar'),
    ]);

    final idText =
        translated[0].trim().isNotEmpty ? translated[0].trim() : idSource;
    final enText =
        translated[1].trim().isNotEmpty ? translated[1].trim() : idSource;
    final arText =
        translated[2].trim().isNotEmpty ? translated[2].trim() : idSource;

    return {
      'id': idText,
      'en': enText,
      'ar': arText,
    };
  }

  Future<void> _onAddPhotoPressed() async {
    if (_isSubmitting) return;
    final l10n = AppLocalizations.of(context)!;

    try {
      final pickedFiles = await _imagePicker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (pickedFiles.isNotEmpty && mounted) {
        setState(() {
          for (final file in pickedFiles) {
            _photos.add(_PhotoItem.local(file));
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.saveFailedWithError(e.toString()))),
      );
    }
  }

  void _setAsCover(int index) {
    if (index < 0 || index >= _photos.length || index == 0) return;
    setState(() {
      final chosen = _photos.removeAt(index);
      _photos.insert(0, chosen);
      _coverPhotoIndex = 0;
    });
  }

  void _removePhoto(int index) {
    if (index < 0 || index >= _photos.length) return;
    setState(() {
      _photos.removeAt(index);
      if (_coverPhotoIndex >= _photos.length) {
        _coverPhotoIndex = 0;
      }
    });
  }

  String _guessMimeType(String ext) {
    switch (ext.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  String _extractExtension(XFile file) {
    final dotIndex = file.name.lastIndexOf('.');
    final rawExt = dotIndex != -1 && dotIndex < file.name.length - 1
        ? file.name.substring(dotIndex + 1).toLowerCase()
        : 'jpg';
    final safeExt = rawExt.replaceAll(RegExp(r'[^a-z0-9]'), '');
    return safeExt.isEmpty ? 'jpg' : safeExt;
  }

  Future<List<String>> _uploadPhotosToSupabaseStorage() async {
    final storage = SupabaseServices.client.storage.from(widget.storageBucket);
    final uploadedUrls = <String>[];

    for (int i = 0; i < _photos.length; i++) {
      final item = _photos[i];
      if (!item.isLocal && item.networkUrl != null) {
        uploadedUrls.add(item.networkUrl!);
        continue;
      }

      final xFile = item.localFile!;
      final bytes = await xFile.readAsBytes();
      final ext = _extractExtension(xFile);
      final timestamp = DateTime.now().microsecondsSinceEpoch;
      final storagePath = 'hotel_covers/${timestamp}_$i.$ext';

      await storage.uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(
          contentType: _guessMimeType(ext),
          upsert: false,
        ),
      );

      final publicUrl = storage.getPublicUrl(storagePath);
      uploadedUrls.add(publicUrl);
    }

    return uploadedUrls;
  }

  String? _nullableTrimmed(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _buildFormattedPriceRange() {
    final raw = _priceRangeController.text.trim();
    if (raw.isEmpty) return null;
    final amount = CurrencyHelper.parseRupiah(raw);
    return CurrencyHelper.formatRupiah(amount);
  }

  Future<void> _saveHotel() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isSubmitting) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() => _isSubmitting = true);

    try {
      final results = await Future.wait([
        _translateToAllLanguages(_nameController.text),
        _translateToAllLanguages(_categoryController.text),
        _translateToAllLanguages(_descriptionController.text),
        _translateToAllLanguages(_familyRoomDescController.text),
        _translateToAllLanguages(_halalBreakfastDescController.text),
        _uploadPhotosToSupabaseStorage(),
      ]);

      if (!mounted) return;

      final nameMap = results[0] as Map<String, String?>;
      final categoryMap = results[1] as Map<String, String?>;
      final descMap = results[2] as Map<String, String?>;
      final familyRoomDescMap = results[3] as Map<String, String?>;
      final halalBreakfastDescMap = results[4] as Map<String, String?>;
      final finalImageUrls = results[5] as List<String>;

      final resolvedNameAr = _nullableTrimmed(nameMap['ar']) ??
          _nullableTrimmed(nameMap['id']) ??
          _nullableTrimmed(nameMap['en']) ??
          _nameController.text.trim();

      final qiblaParsed = double.tryParse(_qiblaDirectionController.text.trim());

      final payload = <String, dynamic>{
        'name_ar': resolvedNameAr,
        'name_en': _nullableTrimmed(nameMap['en']),
        'name_id': _nullableTrimmed(nameMap['id']),
        'description_ar': _nullableTrimmed(descMap['ar']),
        'description_en': _nullableTrimmed(descMap['en']),
        'description_id': _nullableTrimmed(descMap['id']),
        'category_ar': _nullableTrimmed(categoryMap['ar']),
        'category_en': _nullableTrimmed(categoryMap['en']),
        'category_id': _nullableTrimmed(categoryMap['id']),
        'city': _cityController.text.trim(),
        'province': _nullableTrimmed(_provinceController.text),
        'address': _nullableTrimmed(_addressController.text),
        'country': widget.existingHotel?.country ?? 'Indonesia',
        'family_room_available': _familyRoomAvailable,
        'family_room_desc_ar': _nullableTrimmed(familyRoomDescMap['ar']),
        'family_room_desc_en': _nullableTrimmed(familyRoomDescMap['en']),
        'family_room_desc_id': _nullableTrimmed(familyRoomDescMap['id']),
        'halal_breakfast': _halalBreakfast,
        'halal_breakfast_desc_ar':
            _nullableTrimmed(halalBreakfastDescMap['ar']),
        'halal_breakfast_desc_en':
            _nullableTrimmed(halalBreakfastDescMap['en']),
        'halal_breakfast_desc_id':
            _nullableTrimmed(halalBreakfastDescMap['id']),
        'prayer_facilities': _nullableTrimmed(_prayerFacilitiesController.text),
        'qibla_direction_deg': qiblaParsed,
        'price_range': _buildFormattedPriceRange(),
        'is_featured': _isFeatured,
        'is_active': _isActive,
        'image_urls': finalImageUrls,
      };

      if (_isEditMode) {
        context.read<HotelBloc>().add(
              UpdateHotelEvent(
                hotelId: widget.existingHotel!.id,
                hotelData: payload,
              ),
            );
      } else {
        context.read<HotelBloc>().add(CreateHotelEvent(payload));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.saveFailedWithError(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _confirmDeleteHotel() async {
    final hotel = widget.existingHotel;
    if (hotel == null) return;
    final l10n = AppLocalizations.of(context)!;

    final displayName = hotel.getName(_currentLang);
    final confirmed = await CustomAlertDialog.showDeleteDialog(
      context: context,
      title: l10n.deleteHotel,
      content: l10n.confirmDeleteHotel(displayName),
      isDelete: true,
    );

    if (confirmed == true && mounted) {
      context.read<HotelBloc>().add(DeleteHotelEvent(hotel.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: BlocConsumer<HotelBloc, HotelState>(
          listener: (context, state) {
            if (state is HotelError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppErrorMessage.from(state.error, l10n))),
              );
            } else if (state is HotelActionSuccess) {
              Navigator.of(context).pop(true);
            }
          },
          builder: (context, state) {
            final isBusy = state is HotelLoading || _isSubmitting;

            return Column(
              children: [
                // --- TOP APP BAR ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 1,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.maybePop(context),
                              child: const SizedBox(
                                width: 42,
                                height: 42,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: _textDark,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            _isEditMode ? l10n.editHotel : l10n.addHotel,
                            style: AppTextStyles.titleLarge,
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: isBusy ? null : _saveHotel,
                        child: Text(
                          l10n.save,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isBusy ? _textMuted : _primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      children: [
                        // 1. PHOTOS CARD
                        _SectionCard(
                          title: l10n.photos,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  for (int i = 0; i < _photos.length; i++)
                                    _PhotoTile(
                                      item: _photos[i],
                                      isCover: i == _coverPhotoIndex,
                                      coverLabel: l10n.cover,
                                      onSetCover: () => _setAsCover(i),
                                      onRemove: () => _removePhoto(i),
                                    ),
                                  _AddPhotoTile(
                                    label: l10n.addPhoto,
                                    onTap: isBusy ? () {} : _onAddPhotoPressed,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.photoCoverHint,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: l10n.details,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('${l10n.hotelName} *'),
                              CustomTextField(
                                controller: _nameController,
                                hintText: l10n.hotelName,
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return l10n.requiredField;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.category),
                              CustomTextField(
                                controller: _categoryController,
                                hintText: l10n.category,
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.description),
                              CustomTextField(
                                controller: _descriptionController,
                                hintText: l10n.description,
                                minLines: 4,
                                maxLines: 5,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: l10n.location,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('City *'),
                              CustomTextField(
                                controller: _cityController,
                                hintText: 'Yogyakarta',
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'City is required';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              const _FieldLabel('Province'),
                              CustomTextField(
                                controller: _provinceController,
                                hintText: 'DI Yogyakarta',
                              ),
                              const SizedBox(height: 14),
                              const _FieldLabel('Address'),
                              CustomTextField(
                                controller: _addressController,
                                hintText: 'Street, number, district',
                                minLines: 3,
                                maxLines: 4,
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _softSage,
                                    foregroundColor: _primaryGreen,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: widget.existingHotel != null &&
                                          widget.onPickLocationOnMap != null
                                      ? () => widget.onPickLocationOnMap!(
                                            widget.existingHotel!,
                                          )
                                      : null,
                                  icon: const Icon(
                                    Icons.location_on_outlined,
                                    size: 20,
                                  ),
                                  label: Text(
                                    hasCoordinates
                                        ? l10n.changeLocation(
                                            _latitude!.toStringAsFixed(4),
                                            _longitude!.toStringAsFixed(4),
                                          )
                                        : l10n.pickLocationOnMap,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.address),
                              CustomTextField(
                                controller: _addressController,
                                hintText: l10n.address,
                                minLines: 2,
                                maxLines: 4,
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel('${l10n.city} *'),
                              CustomTextField(
                                controller: _cityController,
                                hintText: l10n.city,
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return l10n.requiredField;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.province),
                              CustomTextField(
                                controller: _provinceController,
                                hintText: l10n.province,
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.searchCountry),
                              CustomTextField(
                                controller: _countryController,
                                hintText: l10n.searchCountry,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: l10n.muslimFriendly,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SwitchRow(
                                title: l10n.familyRoom,
                                subtitle: l10n.familyRoomSubtitle,
                                value: _familyRoomAvailable,
                                onChanged: (val) =>
                                    setState(() => _familyRoomAvailable = val),
                              ),
                              const SizedBox(height: 10),
                              _FieldLabel(l10n.noteOptional),
                              CustomTextField(
                                controller: _familyRoomDescController,
                                hintText: l10n.noteOptional,
                              ),
                              const SizedBox(height: 14),
                              _SwitchRow(
                                title: l10n.halalBreakfast,
                                subtitle: l10n.halalBreakfastSubtitle,
                                value: _halalBreakfast,
                                onChanged: (val) =>
                                    setState(() => _halalBreakfast = val),
                              ),
                              const SizedBox(height: 10),
                              _FieldLabel(l10n.noteOptional),
                              CustomTextField(
                                controller: _halalBreakfastDescController,
                                hintText: l10n.noteOptional,
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.prayerFacilities),
                              CustomTextField(
                                controller: _prayerFacilitiesController,
                                hintText: l10n.prayerRoom,
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.qiblaDirection),
                              CustomTextField(
                                controller: _qiblaDirectionController,
                                hintText: '295',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return null;
                                  }
                                  final deg = int.tryParse(val.trim());
                                  if (deg == null || deg < 0 || deg > 359) {
                                    return l10n.qiblaRangeError;
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: l10n.general,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel(l10n.pricePerNightIdr),
                              CustomTextField(
                                controller: _priceRangeController,
                                hintText: '750.000',
                                prefixIcon: Icons.payments_outlined,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  RupiahInputFormatter(),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _FieldLabel(l10n.navigationUrl),
                              CustomTextField(
                                controller: _navigationUrlController,
                                hintText: 'https://maps.app.goo.gl/...',
                                keyboardType: TextInputType.url,
                              ),
                              const SizedBox(height: 12),
                              _SwitchRow(
                                title: l10n.featured,
                                subtitle: l10n.featuredSubtitle,
                                value: _isFeatured,
                                onChanged: (val) =>
                                    setState(() => _isFeatured = val),
                              ),
                              const SizedBox(height: 8),
                              _SwitchRow(
                                title: l10n.active,
                                subtitle: l10n.activeSubtitle,
                                value: _isActive,
                                onChanged: (val) =>
                                    setState(() => _isActive = val),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          text: _isEditMode ? l10n.saveChanges : l10n.saveHotel,
                          isLoading: isBusy,
                          onPressed: isBusy ? null : _saveHotel,
                          backgroundColor: _darkButton,
                          textColor: Colors.white,
                          borderRadius: 999,
                        ),
                        if (_isEditMode) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: PrimaryButton(
                              text: l10n.deleteHotel,
                              icon: Icons.delete_outline_rounded,
                              backgroundColor: _darkButton,
                              textColor: Colors.white,
                              borderRadius: 999,
                              onPressed: isBusy ? null : _confirmDeleteHotel,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  static const Color _textDark = Color(0xFF161B18);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _textDark,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  static const Color _textDark = Color(0xFF161B18);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _textDark,
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: _textMuted,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: _primaryGreen,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final _PhotoItem item;
  final bool isCover;
  final String coverLabel;
  final VoidCallback onSetCover;
  final VoidCallback onRemove;

  const _PhotoTile({
    required this.item,
    required this.isCover,
    required this.coverLabel,
    required this.onSetCover,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = item.isLocal
        ? Image.file(
            File(item.localFile!.path),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _PhotoFallbackBox(),
          )
        : Image.network(
            item.networkUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _PhotoFallbackBox(),
          );

    return GestureDetector(
      onTap: onSetCover,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 82,
              height: 82,
              child: imageWidget,
            ),
          ),
          if (isCover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  coverLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoFallbackBox extends StatelessWidget {
  const _PhotoFallbackBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF274435),
      alignment: Alignment.center,
      child: const Icon(Icons.hotel, color: Colors.white70),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AddPhotoTile({
    required this.label,
    required this.onTap,
  });

  static const Color _borderColor = Color(0xFFD6DDD8);
  static const Color _textDark = Color(0xFF161B18);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: PrimaryButton(
        text: label,
        icon: Icons.add,
        onPressed: onTap,
        backgroundColor: const Color(0xFFFAFBF9),
        textColor: _textDark,
        borderColor: _borderColor,
        borderRadius: 14,
      ),
    );
  }
}