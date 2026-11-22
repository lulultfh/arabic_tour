import 'package:arabic_tour/bloc/emergency/emergency_bloc.dart';
import 'package:arabic_tour/core/services/localization_helper_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/data/models/emergency.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  String? _required(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.fieldRequired;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<EmergencyBloc, EmergencyState>(
      listener: (context, state) {
        if (!_isSaving) return;
        if (state is EmergencyActionSuccess) {
          Navigator.pop(context, true);
        } else if (state is EmergencyError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      
      child: PopScope(
        canPop: !_isSaving,
        child: Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: AppColors.landingInk),
            title: Text(
              _isEditing ? l10n.editContact : l10n.addContact,
              style: const TextStyle(
                color: AppColors.landingInk,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x140F1F17),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label(l10n.contactNameIdHint),
                          TextFormField(
                            controller: _nameIdController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            style: _inputTextStyle,
                            decoration: _decoration(icon: Icons.badge_outlined),
                            validator: (v) => _required(v, l10n),
                          ),
                          const SizedBox(height: 6),

                          _label(l10n.phoneNumber),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: _inputTextStyle,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                            ],
                            decoration: _decoration(
                              icon: Icons.call_outlined,
                              hint: l10n.phoneNumber,
                            ),
                            validator: (v) => _required(v, l10n),
                          ),
                          const SizedBox(height: 18),
                          const Divider(height: 1, color: AppColors.softBorder),
                          const SizedBox(height: 6),

                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              l10n.active,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.landingInk,
                              ),
                            ),
                            value: _isActive,
                            activeTrackColor: AppColors.landingMoss,
                            activeThumbColor: Colors.white,
                            onChanged: (v) => setState(() => _isActive = v),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.pageBackground,
                    border: Border(top: BorderSide(color: AppColors.softBorder)),
                  ),
                  child: PrimaryButton(
                    text: _isEditing ? l10n.saveChanges : l10n.addContact,
                    icon: Icons.check,
                    isLoading: _isSaving,
                    backgroundColor: AppColors.landingInk,
                    textColor: AppColors.landingText,
                    borderRadius: 26,
                    onPressed: _isSaving ? null : _save,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  static const TextStyle _inputTextStyle = TextStyle(
    fontSize: 15,
    color: AppColors.landingInk,
  );

  Widget _label(String text) => Padding(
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

  OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  InputDecoration _decoration({required IconData icon, String? hint}) {
    const errorColor = Color(0xFFC2343A);
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF6B7A70), fontSize: 15),
      prefixIcon: Icon(icon, color: AppColors.landingForest, size: 22),
      filled: true,
      fillColor: AppColors.pageBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: _border(AppColors.softBorder),
      border: _border(AppColors.softBorder),
      focusedBorder: _border(AppColors.landingForest, 1.5),
      errorBorder: _border(errorColor),
      focusedErrorBorder: _border(errorColor, 1.5),
      errorStyle: const TextStyle(color: errorColor, fontSize: 12),
    );
  }
}