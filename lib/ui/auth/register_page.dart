import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_event.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/services/country_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/images.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/core/widget/glass_container.dart';
import 'package:arabic_tour/core/widget/photo_background.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  List<Country> _countries = CountryService.fallbackCountries;
  String? _nationality;
  String? _preferredLanguage;

  @override
  void initState() {
    super.initState();
    CountryService.fetch().then((countries) {
      if (!mounted) return;
      setState(() {
        _countries = countries;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.landingInk,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.registrationSuccess),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pop(context);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: PhotoBackground(
          asset: AppImages.halal,
          alignment: const Alignment(0.1, -1),
          zoom: 1.15,
          scrim: PhotoBackground.strongScrim,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 70, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      Text(
                        l10n.registerTitle,
                        style: AppTextStyles.displayLarge.copyWith(
                          fontSize: 32,
                          height: 1.2,
                          color: AppColors.landingInk,
                          shadows: kPhotoTextShadow,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.registerSubtitle,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontSize: 15,
                          color: AppColors.landingInk,
                          shadows: kPhotoTextShadow,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.landingInk.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.lightSage.withOpacity(0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _fieldLabel(l10n.fullName),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _nameController,
                                hintText: l10n.enterYourName,
                                prefixIcon: Icons.person_outline,
                                glass: true,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return l10n.nameRequired;
                                  }
                                  if (value.trim().length < 2) {
                                    return l10n.nameTooShort;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _fieldLabel(l10n.emailAddress),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _emailController,
                                hintText: l10n.emailAddress,
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                glass: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.emailRequired;
                                  }
                                  if (!_isValidEmail(value)) {
                                    return l10n.invalidEmailFormat;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _fieldLabel(l10n.phoneNumber),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _phoneController,
                                hintText: l10n.phoneNumber,
                                prefixIcon: Icons.phone_android_outlined,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                glass: true,
                                validator: (value) {
                                  if (value == null || value.length < 10) {
                                    return l10n.invalidPhoneNumber;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _fieldLabel(l10n.nationality),
                              const SizedBox(height: 6),
                              _nationalityField(l10n),
                              const SizedBox(height: 14),
                              _fieldLabel(l10n.language),
                              const SizedBox(height: 6),
                              _preferredLanguageField(currentLocale),
                              const SizedBox(height: 14),
                              _fieldLabel(l10n.password),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _passwordController,
                                hintText: l10n.password,
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                glass: true,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.lightSage.withOpacity(0.7),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.passwordRequired;
                                  }
                                  if (value.length < 6) {
                                    return l10n.passwordMinLength;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _fieldLabel(l10n.confirmPassword),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _confirmPasswordController,
                                hintText: l10n.confirmPassword,
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscureConfirmPassword,
                                glass: true,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.lightSage.withOpacity(0.7),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.confirmPasswordRequired;
                                  }
                                  if (value != _passwordController.text) {
                                    return l10n.passwordMismatch;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              BlocBuilder<AuthBloc, AuthState>(
                                builder: (context, state) {
                                  return PrimaryButton(
                                    text: l10n.signUp,
                                    isLoading: state is AuthLoading,
                                    backgroundColor: AppColors.lightSage,
                                    textColor: AppColors.landingInk,
                                    borderRadius: 25,
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        context.read<AuthBloc>().add(
                                              RegisterRequested(
                                                _nameController.text.trim(),
                                                _phoneController.text.trim(),
                                                _emailController.text
                                                    .trim()
                                                    .toLowerCase(),
                                                _passwordController.text,
                                                _nationality ?? '',
                                                _preferredLanguage ??
                                                    currentLocale,
                                              ),
                                            );
                                      }
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    l10n.alreadyHaveAccount,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.lightSage.withOpacity(
                                        0.8,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Text(
                                      l10n.signIn,
                                      style: AppTextStyles.badgeLabel.copyWith(
                                        color: AppColors.lightSage,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GlassPill(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back,
                            color: AppColors.lightSage,
                            size: 20,
                          ),
                        ),
                        GlassContainer(
                          height: 40,
                          borderRadius: 20,
                          blur: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Center(
                            child: DropdownButton<String>(
                              value: currentLocale,
                              isDense: true,
                              underline: const SizedBox.shrink(),
                              alignment: Alignment.center,
                              dropdownColor: AppColors.landingInk,
                              borderRadius: BorderRadius.circular(16),
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.lightSage,
                                size: 18,
                              ),
                              selectedItemBuilder: (context) => const [
                                Center(child: Text('ID')),
                                Center(child: Text('EN')),
                                Center(child: Text('AR')),
                              ],
                              items: [
                                DropdownMenuItem(
                                  value: 'id',
                                  child: Text(
                                    'ID',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.lightSage,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'en',
                                  child: Text(
                                    'EN',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.lightSage,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'ar',
                                  child: Text(
                                    'AR',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.lightSage,
                                    ),
                                  ),
                                ),
                              ],
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.lightSage,
                                fontWeight: FontWeight.w600,
                              ),
                              onChanged: (languageCode) {
                                if (languageCode == null) return;
                                context.read<LanguageBloc>().add(
                                      ChangeLanguageEvent(
                                        Locale(languageCode),
                                      ),
                                    );
                              },
                            ),
                          ),
                        ),
                      ],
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

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.badgeLabel.copyWith(
        color: AppColors.lightSage,
      ),
    );
  }

  Widget _nationalityField(AppLocalizations l10n) {
    return DropdownButtonFormField<String>(
      value: _nationality,
      isExpanded: true,
      decoration: _dropdownDecoration(Icons.flag_outlined),
      hint: Text(
        l10n.selectNationality,
        style: TextStyle(color: AppColors.lightSage.withOpacity(0.78)),
      ),
      dropdownColor: AppColors.landingInk,
      borderRadius: BorderRadius.circular(16),
      iconEnabledColor: AppColors.lightSage,
      style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightSage),
      items: [
        for (final country in _countries)
          DropdownMenuItem(
            value: country.name,
            child: Row(
              children: [
                Text(country.flag),
                const SizedBox(width: 8),
                Expanded(child: Text(country.name)),
              ],
            ),
          ),
      ],
      validator: (value) =>
          value == null ? l10n.nationalityRequired : null,
      onChanged: (value) => setState(() => _nationality = value),
    );
  }

  Widget _preferredLanguageField(String currentLocale) {
    return DropdownButtonFormField<String>(
      value: _preferredLanguage ?? currentLocale,
      isExpanded: true,
      decoration: _dropdownDecoration(Icons.language),
      dropdownColor: AppColors.landingInk,
      borderRadius: BorderRadius.circular(16),
      iconEnabledColor: AppColors.lightSage,
      style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightSage),
      items: const [
        DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
        DropdownMenuItem(value: 'en', child: Text('English')),
        DropdownMenuItem(value: 'ar', child: Text('العربية')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() => _preferredLanguage = value);
        }
      },
    );
  }

  InputDecoration _dropdownDecoration(IconData icon) {
    const errorColor = Color(0xFFFFB4A9);
    final borderRadius = BorderRadius.circular(16);

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      prefixIcon: Icon(icon, color: AppColors.lightSage),
      filled: true,
      fillColor: AppColors.landingInk.withOpacity(0.35),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      errorStyle: const TextStyle(color: errorColor, fontSize: 12),
      enabledBorder: border(AppColors.lightSage.withOpacity(0.22), 1),
      focusedBorder: border(AppColors.lightSage, 1.5),
      errorBorder: border(errorColor, 1),
      focusedErrorBorder: border(errorColor, 2),
    );
  }
}
