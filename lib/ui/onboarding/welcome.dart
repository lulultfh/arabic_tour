import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_event.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/images.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/bottom_bar.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/glass_container.dart';
import 'package:arabic_tour/core/widget/photo_background.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class _PageData {
  final String asset;
  final Alignment alignment;
  final double zoom;
  final Gradient scrim;
  final String title;
  final String desc;

  const _PageData({
    required this.asset,
    required this.alignment,
    required this.zoom,
    required this.scrim,
    required this.title,
    required this.desc,
  });
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  static const _last = 2;
  static const _nextBarHeight = 56.0;
  static const _authBarHeight = 224.0; 

  final _controller = PageController();
  int _index = 0;
  bool _loading = false; 
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int i) => _controller.animateToPage(
        i,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );

  void _login(AuthEvent event) {
    setState(() => _loading = true);
    context.read<AuthBloc>().add(event);
  }

  void _onAuthState(BuildContext context, AuthState state) {
    if (!_loading) return;
    if (state is Authenticated) {
      setState(() => _loading = false);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } else if (state is AuthError) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final base = 24 + safeBottom;

    final pages = [
      _PageData(
        asset: AppImages.discover,
        alignment: const Alignment(-0.7, 0),
        zoom: 1.0,
        scrim: PhotoBackground.bottomScrim,
        title: l10n.onboardingDiscoverTitle,
        desc: l10n.onboardingDiscoverDesc,
      ),
      _PageData(
        asset: AppImages.halal,
        alignment: const Alignment(0.1, 0),
        zoom: 1.0,
        scrim: PhotoBackground.bottomScrim,
        title: l10n.onboardingHalalTitle,
        desc: l10n.onboardingHalalDesc,
      ),
      _PageData(
        asset: AppImages.start,
        alignment: const Alignment(0.7, 0.2),
        zoom: 1.5,
        scrim: PhotoBackground.strongScrim,
        title: l10n.onboardingStartTitle,
        desc: l10n.onboardingStartDesc,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.landingInk,
      body: BlocListener<AuthBloc, AuthState>(
        listener: _onAuthState,
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => _PhotoPage(
                data: pages[i],
                index: i,
                bottomInset:
                    base + (i == _last ? _authBarHeight : _nextBarHeight) + 16,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GlassPill(
                      child: Text(
                        'Arabic Tour',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.lightSage,
                        ),
                      ),
                    ),
                    Visibility(
                      visible: _index < _last,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: GlassPill(
                        onTap: () => _goTo(_last),
                        child: Text(
                          l10n.onboardingSkip,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.lightSage,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: base,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _index < _last
                    ? Align(
                        key: const ValueKey('next'),
                        alignment: AlignmentDirectional.centerEnd,
                        child: IconButton.filled(
                          onPressed: () => _goTo(_index + 1),
                          tooltip: l10n.onboardingNext,
                          icon: const Icon(Icons.arrow_forward),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.lightSage,
                            foregroundColor: AppColors.landingInk,
                            fixedSize: const Size(56, 56),
                          ),
                        ),
                      )
                    : _AuthBar(
                        key: const ValueKey('auth'),
                        loading: _loading,
                        onGoogle: () => _login(GoogleLoginRequested()),
                        onApple: () => _login(AppleLoginRequested()),
                        onGuest: () => Navigator.pushNamed(context, '/dashboard'),
                        onEmail: () => Navigator.pushNamed(context, '/login'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPage extends StatelessWidget {
  final _PageData data;
  final int index;
  final double bottomInset;

  const _PhotoPage({
    required this.data,
    required this.index,
    required this.bottomInset,
  });

  @override
  Widget build(BuildContext context) {
    return PhotoBackground(
      asset: data.asset,
      alignment: data.alignment,
      zoom: data.zoom,
      scrim: data.scrim,
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Dots(index: index),
              const SizedBox(height: 14),
              Text(
                data.title,
                style: AppTextStyles.displayLarge.copyWith(
                  fontSize: 32,
                  height: 1.2,
                  shadows: kPhotoTextShadow,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data.desc,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontSize: 15,
                  shadows: kPhotoTextShadow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int index;
  const _Dots({required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsetsDirectional.only(end: 6),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? AppColors.lightSage
                : AppColors.lightSage.withOpacity(0.45),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _AuthBar extends StatelessWidget {
  final bool loading;
  final VoidCallback onGoogle;
  final VoidCallback onApple;
  final VoidCallback onEmail;
  final VoidCallback onGuest;

  const _AuthBar({
    super.key,
    required this.loading,
    required this.onGoogle,
    required this.onApple,
    required this.onEmail,
    required this.onGuest,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(
          text: l10n.continueWithGoogle,
          icon: Icons.g_mobiledata_rounded,
          isLoading: loading,
          backgroundColor: AppColors.lightSage,
          textColor: AppColors.landingInk,
          borderRadius: 25,
          onPressed: onGoogle,
        ),
        const SizedBox(height: 10),
        GlassButton(
          label: l10n.continueWithApple,
          icon: Icons.apple,
          onPressed: loading ? null : onApple,
        ),
        const SizedBox(height: 10),
        GlassButton(
          label: l10n.continueWithEmail,
          icon: Icons.mail_outline,
          onPressed: loading ? null : onEmail,
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: loading ? null : onGuest,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.lightSage,
            minimumSize: const Size(48, 44),
          ),
          child: Text(
            l10n.browseAsGuest,
            style: AppTextStyles.bodyLarge.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              color: AppColors.lightSage,
            ),
          ),
        ),
      ],
    );
  }
}
