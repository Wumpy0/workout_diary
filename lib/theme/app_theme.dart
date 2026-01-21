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
  /// Светлая тема приложения
  static ThemeData get light => AppThemeLight.build();

  /// Тёмная тема приложения
  static ThemeData get dark => AppThemeDark.build();
}
