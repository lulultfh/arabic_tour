import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/images.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/glass_container.dart';
import 'package:arabic_tour/core/widget/photo_background.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Layar pertama saat aplikasi dibuka pertama kali: pilih bahasa.
/// Memilih kartu mengirim ChangeLanguageEvent ke LanguageBloc (tersimpan oleh
/// HydratedBloc), jadi tampilan langsung berubah, termasuk RTL untuk Arab.
class ChooseLanguagePage extends StatelessWidget {
  const ChooseLanguagePage({super.key});

  static const _options = [
    ('ar', 'العربية', 'Arabic'),
    ('en', 'English', 'English'),
    ('id', 'Bahasa Indonesia', 'Indonesian'),
  ];

  static const _phrases = {
    'ar': 'اختر لغتك',
    'en': 'Choose your language',
    'id': 'Pilih bahasa',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = context.watch<LanguageBloc>().state.locale.languageCode;
    final others = _phrases.entries
        .where((e) => e.key != current)
        .map((e) => e.value)
        .join('  ·  ');

    return Scaffold(
      backgroundColor: AppColors.landingInk,
      body: PhotoBackground(
        asset: AppImages.halal,
        alignment: const Alignment(0.1, -1),
        zoom: 1.25,
        scrim: PhotoBackground.fullScrim,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: GlassPill(
                          child: Text(
                            'Arabic Tour',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.lightSage,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 56),
                      const GlassContainer(
                        width: 72,
                        height: 72,
                        borderRadius: 36,
                        child: Icon(
                          Icons.language,
                          size: 34,
                          color: AppColors.lightSage,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.chooseLanguage,
                        style: AppTextStyles.displayLarge.copyWith(
                          fontSize: 32,
                          height: 1.2,
                          shadows: kPhotoTextShadow,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        others,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontSize: 15,
                          shadows: kPhotoTextShadow,
                        ),
                      ),
                      const SizedBox(height: 28),
                      for (final o in _options) ...[
                        _LangTile(
                          native: o.$2,
                          english: o.$3,
                          selected: current == o.$1,
                          onTap: () => context.read<LanguageBloc>().add(
                                ChangeLanguageEvent(Locale(o.$1)),
                              ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const Spacer(),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: l10n.continueLabel,
                        backgroundColor: AppColors.lightSage,
                        textColor: AppColors.landingInk,
                        borderRadius: 25,
                        onPressed: () {
                          context.read<LanguageBloc>().add(
                                ChangeLanguageEvent(Locale(current)),
                              );
                          Navigator.pushReplacementNamed(context, '/welcome');
                        },
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          l10n.languageChangeLater,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.lightSage,
                            shadows: kPhotoTextShadow,
                          ),
                        ),
                      ),
                    ],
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

class _LangTile extends StatelessWidget {
  final String native;
  final String english;
  final bool selected;
  final VoidCallback onTap;

  const _LangTile({
    required this.native,
    required this.english,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GlassContainer(
        height: 68,
        borderRadius: 22,
        opacity: selected ? 0.24 : 0.12,
        borderColor: selected ? AppColors.lightSage : null,
        borderWidth: selected ? 1.5 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          native,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 19,
                            color: AppColors.lightSage,
                          ),
                        ),
                        Text(
                          english,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.lightSage,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? AppColors.lightSage : null,
                      border: selected
                          ? null
                          : Border.all(
                              color: AppColors.lightSage.withOpacity(0.7),
                              width: 1.5,
                            ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: AppColors.landingInk,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}