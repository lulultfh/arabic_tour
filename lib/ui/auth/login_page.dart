import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_event.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/bottom_bar.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_loading.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/ui/auth/register_page.dart';
import 'package:arabic_tour/ui/profile/edit_profile_page.dart';
import 'package:arabic_tour/ui/profile/profile_page.dart';
// import 'package:arabic_tour/ui/profile/setting_page.dart';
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
    final double screenHeight = MediaQuery.of(context).size.height;
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.lightSage,
      resizeToAvoidBottomInset: false,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            AppLoadingWidget.showLoadingDialog(context);
          }
          if (state is Authenticated) {
            AppLoadingWidget.hideLoadingDialog(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Selamat datang kembali, ${state.user.full_name}!',
                ),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
            );
          }
          if (state is AuthError) {
            AppLoadingWidget.hideLoadingDialog(context);
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text("Gagal Masuk"),
                content: Text(state.message),
              ),
            );
          }
          // if (state is AuthError) {
          //   AppLoadingWidget.hideLoadingDialog(context);
          //   showDialog(
          //     context: context,
          //     builder: (_) => AlertDialog(
          //       title: Text("Error"),
          //       content: Text("Email atau password salah"),
          //     ),
          //   );
          // }
        },
        child: Stack(
          children: [
            Column(
              children: [
                ClipPath(
                  clipper: CurveClipper(),
                  child: Container(
                    height: screenHeight * 0.50,
                    width: MediaQuery.of(context).size.width + 2.0,
                    color: AppColors.darkRed,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(height: 120),
<<<<<<< HEAD
=======
                          // SizedBox(
                          //   height: 100,
                          //   child: Image.asset(
                          //     'assets/logo1.png',
                          //     fit: BoxFit.contain,
                          //   ),
                          // ),
                          const SizedBox(height: 8),
>>>>>>> develop
                          const Text(
                            'Welcome Back!!!',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: MediaQuery.of(context).size.width + 2.0,
                    color: AppColors.lightSage,
                  ),
                ),
              ],
            ),
            Positioned.fill(
              top: (screenHeight * 0.30) - 30,
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(
                    left: 24.0,
                    right: 24.0,
                    top: 16.0,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
                  ),
                  child: Card(
                    color: Colors.white,
                    elevation: 5,
                    shadowColor: Colors.black45,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 28.0,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
<<<<<<< HEAD
                            const Text('Login',textAlign: TextAlign.left,style: AppTextStyles.headlineLarge),
=======
                            const Text(
                              'Login',
                              textAlign: TextAlign.left,
                              style: AppTextStyles.headlineLarge,
                            ),
>>>>>>> develop
                            const SizedBox(height: 4),
                            const Text(
                              'Silakan masuk untuk menikmati burger terbaik',
                              textAlign: TextAlign.left,
                              style: AppTextStyles.titleMedium,
                            ),
                            const SizedBox(height: 28),

<<<<<<< HEAD
                            const Text('Email',style: AppTextStyles.badgeLabel),
=======
                            const Text(
                              'Email',
                              style: AppTextStyles.badgeLabel,
                            ),
>>>>>>> develop
                            const SizedBox(height: 6),
                            CustomTextField(
                              controller: _emailController,
                              hintText: 'Masukkan email Anda',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'Email tidak boleh kosong';
                                }
                                if (!_isValidEmail(val)) {
                                  return 'Format email tidak valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

<<<<<<< HEAD
                            const Text('Password',style: AppTextStyles.badgeLabel),
=======
                            const Text(
                              'Password',
                              style: AppTextStyles.badgeLabel,
                            ),
>>>>>>> develop
                            const SizedBox(height: 6),
                            CustomTextField(
                              controller: _passwordController,
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              //autovalidateMode: AutovalidateMode.onUserInteraction,
                              hintText: 'Masukkan password',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.darkOlive,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'Password tidak boleh kosong';
                                }
                                if (val.length < 6) {
                                  return 'Password minimal 6 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return PrimaryButton(
                                  text: 'Masuk',
                                  isLoading: state is AuthLoading,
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
                                );
                              },
                            ),
                            const SizedBox(height: 20),

                            Row(
                              children: const [
                                Expanded(
                                  child: Divider(
                                    color: AppColors.darkBrown,
                                    thickness: 0.5,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.0,
                                  ),
                                  child: Text(
                                    'atau',
                                    style: TextStyle(
                                      color: AppColors.darkBrown,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: AppColors.darkBrown,
                                    thickness: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.lightSage,
                                  side: const BorderSide(
                                    color: AppColors.lightSage,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.g_mobiledata_rounded,
                                  size: 32,
                                  color: AppColors.mediumBrown,
                                ),
                                label: const Text(
                                  'Masuk dengan Google',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () {
                                  context.read<AuthBloc>().add(
                                    GoogleLoginRequested(),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 24),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Belum punya akun? ',
                                  style: AppTextStyles.bodySmall,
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
                                  child: const Text(
                                    'Daftar Sekarang',
                                    style: AppTextStyles.badgeLabel,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 40);

    var controlPoint = Offset(size.width / 2, size.height + 15);
    var endPoint = Offset(size.width, size.height - 40);

    path.quadraticBezierTo(
      controlPoint.dx,
      controlPoint.dy,
      endPoint.dx,
      endPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
