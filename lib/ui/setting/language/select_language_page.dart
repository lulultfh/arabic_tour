import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';

class SelectLanguagePage extends StatelessWidget {
  const SelectLanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.watch<LanguageBloc>().state.locale.languageCode;

    final languages = [
      {'code': 'id', 'name': 'Indonesia', 'native': 'Indonesia'},
      {'code': 'en', 'name': 'English', 'native': 'English'},
      {'code': 'ar', 'name': 'Arabic', 'native': 'العربية'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(currentLocale == 'ar' ? 'اللغة' : (currentLocale == 'en' ? 'Language' : 'Bahasa')),
      ),
      body: ListView.builder(
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          final isSelected = currentLocale == lang['code'];

          return ListTile(
            title: Text(lang['native']!),
            subtitle: Text(lang['name']!),
            trailing: isSelected
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
              context.read<LanguageBloc>().add(
                    ChangeLanguageEvent(Locale(lang['code']!)),
                  );
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}