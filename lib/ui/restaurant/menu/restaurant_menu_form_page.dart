import 'dart:io';

import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class _MenuCategoryOption {
  final String value;
  final String Function(AppLocalizations l10n) labelBuilder;
  final IconData icon;

  const _MenuCategoryOption({
    required this.value,
    required this.labelBuilder,
    required this.icon,
  });
}

class RestaurantMenuFormPage extends StatefulWidget {
  final String restaurantId;
  final RestaurantMenuItemModel? existingMenu;

  const RestaurantMenuFormPage({
    super.key,
    required this.restaurantId,
    this.existingMenu,
  });

  @override
  State<RestaurantMenuFormPage> createState() => _RestaurantMenuFormPageState();
}

class _RestaurantMenuFormPageState extends State<RestaurantMenuFormPage> {
  static const Color _softBorder = Color(0xFFD6CEC8);

  static final List<_MenuCategoryOption> _categoryOptions = [
    _MenuCategoryOption(
      value: 'makanan',
      labelBuilder: (l10n) => l10n.menuCategoryFood,
      icon: Icons.dinner_dining_rounded,
    ),
    _MenuCategoryOption(
      value: 'minuman',
      labelBuilder: (l10n) => l10n.menuCategoryDrink,
      icon: Icons.local_cafe_rounded,
    ),
    _MenuCategoryOption(
      value: 'snack',
      labelBuilder: (l10n) => l10n.menuCategorySnack,
      icon: Icons.bakery_dining_rounded,
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descController;

  String _selectedCategory = 'makanan';
  String? _imagePath;
  bool _isAvailable = true;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingMenu != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMenu;
    _nameController = TextEditingController(
      text: existing?.nameId ?? existing?.nameAr ?? '',
    );
    _priceController = TextEditingController(
      text: (existing != null && existing.price > 0)
          ? CurrencyHelper.formatThousands(existing.price.toStringAsFixed(0))
          : '',
    );
    _descController = TextEditingController(
      text: existing?.descriptionId ?? '',
    );
    _selectedCategory = RestaurantMenuItemModel.normalizeCategory(
      existing?.categoryMenu,
    );
    _imagePath = existing?.imageUrl;
    _isAvailable = existing?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  bool get _isLocalImage {
    final path = _imagePath;
    if (path == null || path.isEmpty) return false;
    return !path.startsWith('http://') &&
        !path.startsWith('https://') &&
        (path.startsWith('/') || path.contains(':\\'));
  }

  Future<void> _pickMenuPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1200,
    );
    if (picked != null && mounted) {
      setState(() => _imagePath = picked.path);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    final nameId = _nameController.text.trim();
    final descId = _descController.text.trim();
    final priceVal = CurrencyHelper.parseRupiah(_priceController.text);

    try {
      final results = await Future.wait<String>([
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
      final savedItem = RestaurantMenuItemModel(
        id: widget.existingMenu?.id ?? '',
        restaurantId: widget.restaurantId,
        nameAr: results[0].isNotEmpty ? results[0] : nameId,
        nameEn: results[1],
        nameId: nameId,
        descriptionAr: results[2].isNotEmpty ? results[2] : null,
        descriptionEn: results[3].isNotEmpty ? results[3] : null,
        descriptionId: descId.isNotEmpty ? descId : null,
        price: priceVal,
        currency: 'IDR',
        categoryMenu: _selectedCategory,
        imageUrl: _imagePath,
        isAvailable: _isAvailable,
      );

      Navigator.pop(context, savedItem);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFEBE5E3),
      appBar: AppBar(
        title: Text(
          _isEditMode ? l10n.editMenu : l10n.addMenu,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: _isSaving ? null : () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickMenuPhoto,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _softBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: (_imagePath != null && _imagePath!.isNotEmpty)
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            _isLocalImage
                                ? Image.file(
                                    File(_imagePath!),
                                    fit: BoxFit.cover,
                                  )
                                : Image.network(
                                    widget.existingMenu?.resolvedImageUrl ??
                                        _imagePath!,
                                    fit: BoxFit.cover,
                                  ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () => setState(() => _imagePath = null),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_a_photo_outlined,
                              color: AppColors.darkRed,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.addMenuPhotoOptional,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),

              Text(
                l10n.menuCategory,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: _categoryOptions.map((opt) {
                  final isSelected = _selectedCategory == opt.value;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: opt == _categoryOptions.last ? 0 : 8,
                      ),
                      child: InkWell(
                        onTap: () =>
                            setState(() => _selectedCategory = opt.value),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF7A4341)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF7A4341)
                                  : _softBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                opt.icon,
                                size: 17,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF7A4341),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                opt.labelBuilder(l10n),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _nameController,
                hintText: l10n.menuNameHint,
                prefixIcon: Icons.restaurant_menu,
                borderColor: _softBorder,
                validator: (val) => val == null || val.trim().isEmpty
                    ? l10n.menuNameRequired
                    : null,
              ),
              const SizedBox(height: 14),

              CustomTextField(
                controller: _priceController,
                hintText: l10n.menuPriceHint,
                prefixText: 'Rp ',
                borderColor: _softBorder,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  RupiahInputFormatter(),
                ],
                validator: (val) {
                  final parsed = CurrencyHelper.parseRupiah(val ?? '');
                  if (parsed <= 0) return l10n.menuPriceRequired;
                  return null;
                },
              ),
              const SizedBox(height: 14),

              CustomTextField(
                controller: _descController,
                hintText: l10n.menuShortDescOptionalHint,
                borderColor: _softBorder,
                minLines: 2,
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _softBorder),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.menuAvailable,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _isAvailable,
                  activeTrackColor: AppColors.mediumBrown,
                  onChanged: (val) => setState(() => _isAvailable = val),
                ),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                text: _isEditMode ? l10n.saveChanges : l10n.saveMenu,
                isLoading: _isSaving,
                icon: Icons.check,
                onPressed: _submitForm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}