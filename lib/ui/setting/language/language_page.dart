import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'select_language_page.dart';

class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLocale =
        context.watch<LanguageBloc>().state.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.pageBackground,
        foregroundColor: AppColors.landingInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          currentLocale == 'ar'
              ? 'اللغة'
              : (currentLocale == 'en' ? 'Language' : 'Bahasa aplikasi'),
        ),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language, color: AppColors.landingForest),
            title: Text(
              currentLocale == 'ar'
                  ? 'لغة التطبيق'
                  : (currentLocale == 'en'
                      ? 'App language'
                      : 'Bahasa aplikasi'),
              style: const TextStyle(color: AppColors.landingInk),
            ),
            subtitle: Text(
              _getLanguageName(currentLocale),
              style: const TextStyle(color: AppColors.mutedText),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.landingSage,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SelectLanguagePage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'id':
        return 'Indonesia';
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      default:
        return 'Indonesia';
    }
  }
}