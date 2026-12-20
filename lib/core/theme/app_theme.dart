import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme_light.dart';
import 'app_theme_dark.dart';

class AppTheme {
  // Кэширование тем чтобы избежать пересоздания при каждом доступе
  static ThemeData? _lightTheme;
  static ThemeData? _darkTheme;

  /// Светлая тема приложения
  ///
  /// Кэшируется после первого построения для оптимизации перформанса.
  static ThemeData get light =>
      _lightTheme ??= _applyDefaults(AppThemeLight.build());

  /// Тёмная тема приложения
  ///
  /// Кэшируется после первого построения для оптимизации перформанса.
  static ThemeData get dark =>
      _darkTheme ??= _applyDefaults(AppThemeDark.build());

  static ThemeData _applyDefaults(ThemeData theme) {
    final colors = theme.extension<AppColorsTheme>()!;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.borderColor),
    );
    return theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}

extension InputDecorationBorder on InputDecoration {
  /// Сохраняет форму и цвет нестандартной рамки при фокусе.
  InputDecoration withFieldBorder(OutlineInputBorder outline) {
    return copyWith(
        border: outline, enabledBorder: outline, focusedBorder: outline);
  }
}
