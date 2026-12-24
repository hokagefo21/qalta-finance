import 'package:shared_preferences/shared_preferences.dart';

/// Настройки, которые хранятся на телефоне и восстанавливаются при запуске.
class SettingsRepository {
  SettingsRepository(this._prefs);

  static const _localeKey = 'locale';
  static const _themeKey = 'themeMode';
  static const _filterKey = 'operationFilter';

  final SharedPreferences _prefs;

  String? get locale => _prefs.getString(_localeKey);
  String? get themeMode => _prefs.getString(_themeKey);
  String? get operationFilter => _prefs.getString(_filterKey);

  Future<void> saveLocale(String value) => _prefs.setString(_localeKey, value);
  Future<void> saveThemeMode(String value) =>
      _prefs.setString(_themeKey, value);
  Future<void> saveOperationFilter(String value) =>
      _prefs.setString(_filterKey, value);
}
