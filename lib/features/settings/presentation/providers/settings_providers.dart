import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../settings/core/constants.dart';

/// Глобальная переменная для инициализированного SharedPreferences
/// 
/// Инициализируется в main() перед запуском приложения.
/// Используется всеми провайдерами для доступа к сохранённым данным.
late final SharedPreferences _sharedPreferences;

/// Инициализирует глобальный экземпляр SharedPreferences
/// 
/// ВАЖНО: Должна быть вызвана в main() перед runApp()
Future<void> initializeSharedPreferences() async {
  _sharedPreferences = await SharedPreferences.getInstance();
}

/// StateNotifier для управления темой приложения
/// 
/// Отвечает за:
/// - Загрузку сохранённого режима темы из SharedPreferences
/// - Переключение между светлой и тёмной темой
/// - Сохранение выбора пользователя
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark) {
    _loadThemeMode();
  }

  /// Загрузить сохранённый режим темы из SharedPreferences
  void _loadThemeMode() {
    final themeModeString = _sharedPreferences.getString(SettingsConstants.sharedPrefsThemeKey) ?? 
        SettingsConstants.sharedPrefsThemeDark;
    state = themeModeString == SettingsConstants.sharedPrefsThemeLight 
        ? ThemeMode.light 
        : ThemeMode.dark;
  }

  /// Установить новый режим темы и сохранить в SharedPreferences
  Future<void> setThemeMode(ThemeMode themeMode) async {
    state = themeMode;
    await _sharedPreferences.setString(
      SettingsConstants.sharedPrefsThemeKey,
      themeMode == ThemeMode.light 
          ? SettingsConstants.sharedPrefsThemeLight 
          : SettingsConstants.sharedPrefsThemeDark,
    );
  }

  /// Переключить между темной и светлой темой
  Future<void> toggleThemeMode() async {
    final newThemeMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newThemeMode);
  }
}

/// StateNotifierProvider для управления темой приложения
/// 
/// Предоставляет текущий режим темы и методы для его изменения.
/// 
/// Использование:
/// ```dart
/// // Получить текущую тему
/// final themeMode = ref.watch(themeModeProvider);
/// 
/// // Переключить тему
/// ref.read(themeModeProvider.notifier).toggleThemeMode();
/// ```
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});



