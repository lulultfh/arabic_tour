import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_event.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/images.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/bottom_bar.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_loading.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/core/widget/glass_container.dart';
import 'package:arabic_tour/core/widget/photo_background.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/auth/register_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = Localizations.localeOf(context).languageCode;

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.landingInk,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            AppLoadingWidget.showLoadingDialog(context);
          } else if (state is Authenticated) {
            AppLoadingWidget.hideLoadingDialog(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.loginSuccess(state.user.full_name)),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
              (route) => false,
            );
          } else if (state is AuthError) {
            AppLoadingWidget.hideLoadingDialog(context);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
          }
        },
        child: PhotoBackground(
          asset: AppImages.start,
          alignment: const Alignment(0, 0),
          zoom: 1,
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
                      const SizedBox(height: 250),
                      Text(
                        l10n.loginTitle,
                        style: AppTextStyles.displayLarge.copyWith(
                          fontSize: 32,
                          height: 1.2,
                          color: AppColors.white,
                          shadows: kPhotoTextShadow,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.loginSubtitle,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontSize: 15,
                          color: AppColors.white,
                          shadows: kPhotoTextShadow,
                        ),
                      ),
                      const SizedBox(height: 40),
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
                              Text(
                                l10n.emailAddress,
                                style: AppTextStyles.badgeLabel.copyWith(
                                  color: AppColors.lightSage,
                                ),
                              ),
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
                              const SizedBox(height: 16),
                              Text(
                                l10n.password,
                                style: AppTextStyles.badgeLabel.copyWith(
                                  color: AppColors.lightSage,
                                ),
                              ),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _passwordController,
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                hintText: l10n.password,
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
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(50, 30),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    l10n.forgotPassword,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.lightSage,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              PrimaryButton(
                                text: l10n.signIn,
                                backgroundColor: AppColors.lightSage,
                                textColor: AppColors.landingInk,
                                borderRadius: 25,
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    context.read<AuthBloc>().add(
                                      LoginRequested(
                                        _emailController.text.trim(),
                                        _passwordController.text,
                                      ),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    l10n.noAccount,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.lightSage.withOpacity(
                                        0.8,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const RegisterPage(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      l10n.signUp,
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
                            size: 18,
                          ),
                        ),
                        GlassContainer(
                          height: 40,
                          borderRadius: 15,
                          blur: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Center(
                            child: DropdownButton<String>(
                              value: currentLocale,
                              isDense: true,
                              underline: const SizedBox.shrink(),
                              alignment: Alignment.center,
                              dropdownColor: AppColors.landingInk,
                              borderRadius: BorderRadius.circular(15),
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
                                    style: AppTextStyles.bodyLarge.copyWith(
                                      color: AppColors.lightSage,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'en',
                                  child: Text(
                                    'EN',
                                    style: AppTextStyles.bodyLarge.copyWith(
                                      color: AppColors.lightSage,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'ar',
                                  child: Text(
                                    'AR',
                                    style: AppTextStyles.bodyLarge.copyWith(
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
                                  ChangeLanguageEvent(Locale(languageCode)),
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
}
