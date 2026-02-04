import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../presentation/constants/settings_constants.dart';

/// Реализация SettingsRepository с использованием SharedPreferences
///
/// Отвечает за сохранение и загрузку настроек приложения
/// в локальное хранилище устройства.
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<AppSettingsEntity> getSettings() async {
    final themeModeString = _prefs.getString(
          SettingsConstants.sharedPrefsThemeKey,
        ) ??
        SettingsConstants.sharedPrefsThemeDark;

    final themeMode = _parseThemeMode(themeModeString);

    return AppSettingsEntity(themeMode: themeMode);
  }

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) async {
    final themeModeString = themeMode == ThemeMode.light
        ? SettingsConstants.sharedPrefsThemeLight
        : SettingsConstants.sharedPrefsThemeDark;

    await _prefs.setString(
      SettingsConstants.sharedPrefsThemeKey,
      themeModeString,
    );
  }

  /// Преобразовать строку в ThemeMode
  ///
  /// Возвращает ThemeMode.dark при неизвестном значении.
  ThemeMode _parseThemeMode(String themeModeString) {
    return themeModeString == SettingsConstants.sharedPrefsThemeLight
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}
