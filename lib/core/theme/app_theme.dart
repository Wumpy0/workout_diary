import 'package:flutter/material.dart';
import 'app_theme_light.dart';
import 'app_theme_dark.dart';


class AppTheme {
  // Кэширование тем чтобы избежать пересоздания при каждом доступе
  static ThemeData? _lightTheme;
  static ThemeData? _darkTheme;

  /// Светлая тема приложения
  /// 
  /// Кэшируется после первого построения для оптимизации перформанса.
  static ThemeData get light => _lightTheme ??= AppThemeLight.build();

  /// Тёмная тема приложения
  /// 
  /// Кэшируется после первого построения для оптимизации перформанса.
  static ThemeData get dark => _darkTheme ??= AppThemeDark.build();
}
