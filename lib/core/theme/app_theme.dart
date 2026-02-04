import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_theme_light.dart';
import 'app_theme_dark.dart';

/// Тема приложения - точка входа для всех тем
/// 
/// Используется как фасад для получения светлой и тёмной тем.
/// Импортирует и переиспользует [AppThemeLight] и [AppThemeDark].
/// 
/// **Преимущества такой структуры:**
/// - DRY (Don't Repeat Yourself): цвета хранятся в одном месте [AppColors]
/// - Модульность: каждая тема в отдельном файле
/// - Масштабируемость: добавить новую тему легко - создать новый файл
/// - Поддержка: изменить цвет - сделать в [AppColors] и все темы обновятся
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
