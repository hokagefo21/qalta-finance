import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show Locale, ThemeMode;

import '../repositories/settings_repository.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.locale, required this.themeMode});

  final Locale locale;
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [locale, themeMode];
}

/// Язык и тема. MaterialApp слушает этот кубит, поэтому перезапуск не нужен.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository)
    : super(
        SettingsState(
          locale: Locale(_repository.locale ?? 'ru'),
          themeMode:
              ThemeMode.values.asNameMap()[_repository.themeMode] ??
              ThemeMode.system,
        ),
      );

  final SettingsRepository _repository;

  Future<void> setLocale(Locale locale) {
    emit(SettingsState(locale: locale, themeMode: state.themeMode));
    return _repository.saveLocale(locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) {
    emit(SettingsState(locale: state.locale, themeMode: mode));
    return _repository.saveThemeMode(mode.name);
  }
}
