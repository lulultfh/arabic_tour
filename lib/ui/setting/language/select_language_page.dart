import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectLanguagePage extends StatelessWidget {
  const SelectLanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentCode = context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();

    const languages = [
      {
        'code': 'id',
        'native': 'Indonesia',
        'subtitle': 'Bahasa Indonesia',
        'badge': 'ID',
      },
      {
        'code': 'en',
        'native': 'English',
        'subtitle': 'English',
        'badge': 'EN',
      },
      {
        'code': 'ar',
        'native': 'العربية',
        'subtitle': 'Arabic',
        'badge': 'AR',
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Center(
            child: Material(
              color: AppColors.lightSage.withValues(alpha: 0.25),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back,
                    color: AppColors.black,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          l10n.chooseLanguage,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.black,
            letterSpacing: -0.4,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.languageChangeLater,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.darkOlive,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              for (int i = 0; i < languages.length; i++) ...[
                _LanguageCleanCard(
                  badge: languages[i]['badge']!,
                  nativeName: languages[i]['native']!,
                  subtitle: languages[i]['subtitle']!,
                  isSelected: currentCode == languages[i]['code'],
                  onTap: () {
                    context.read<LanguageBloc>().add(
                          ChangeLanguageEvent(Locale(languages[i]['code']!)),
                        );
                    Navigator.pop(context);
                  },
                ),
                if (i < languages.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCleanCard extends StatelessWidget {
  final String badge;
  final String nativeName;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCleanCard({
    required this.badge,
    required this.nativeName,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? AppColors.landingForest
                  : AppColors.lightSage,
              width: isSelected ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.landingForest
                      : AppColors.lightSage.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? AppColors.white
                        : AppColors.deepForestGreen,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nativeName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.darkOlive,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: AppColors.landingForest,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.white,
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}