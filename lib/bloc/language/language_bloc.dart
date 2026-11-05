import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'language_event.dart';
part 'language_state.dart';

class LanguageBloc extends HydratedBloc<LanguageEvent, LanguageState> {
  LanguageBloc() : super(const LanguageInitial(Locale('id'))) {
    on<ChangeLanguageEvent>(_onChangeLanguage);
  }

  void _onChangeLanguage(
    ChangeLanguageEvent event,
    Emitter<LanguageState> emit,
  ) {
    emit(LanguageChanged(event.locale));
  }

  @override
  LanguageState? fromJson(Map<String, dynamic> json) {
    final languageCode = json['language_code'] as String?;
    if (languageCode != null) {
      return LanguageChanged(Locale(languageCode));
    }
    return null;
  }

  @override
  Map<String, dynamic>? toJson(LanguageState state) {
    return {'language_code': state.locale.languageCode};
  }
}