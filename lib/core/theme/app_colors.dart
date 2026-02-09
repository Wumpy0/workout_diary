import 'package:flutter/material.dart';

/// Централизованная палитра всех цветов приложения
/// Используется обеими темами (светлой и тёмной)
class AppColors {
  // ============= PRIMARY COLORS =============
  /// Основной цвет приложения (Indigo)
  static const Color primaryIndigo = Color(0xFF6366F1);
  static const Color primaryIndigo600 = Color(0xFF4F46E5);
  static const Color primaryIndigoLight = Color(0xFFE0E7FF);

  // ============= SEMANTIC COLORS =============
  /// Цвет успеха (Green)
  static const Color successGreen = Color(0xFF10B981);

  /// Цвет ошибки (Red)
  static const Color dangerRed = Color(0xFFEF4444);

  /// Цвет предупреждения (Amber)
  static const Color warningAmber = Color(0xFFF59E0B);

  // ============= LIGHT THEME COLORS =============
  /// Фоновый цвет светлой темы
  static const Color lightBackground = Color(0xFFFAFAFA);

  /// Цвет поверхности светлой темы
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Основной текст светлой темы
  static const Color lightTextPrimary = Color(0xFF1F2937);

  /// Вторичный текст светлой темы
  static const Color lightTextSecondary = Color(0xFF6B7280);

  /// Цвет границ светлой темы
  static const Color lightBorder = Color(0xFFE5E7EB);

  // ============= DARK THEME COLORS =============
  /// Фоновый цвет тёмной темы
  static const Color darkBackground = Color(0xFF0F172A);

  /// Цвет поверхности тёмной темы
  static const Color darkSurface = Color(0xFF1E293B);

  /// Основной текст тёмной темы
  static const Color darkTextPrimary = Color(0xFFF1F5F9);

  /// Вторичный текст тёмной темы
  static const Color darkTextSecondary = Color(0xFFA0AEC0);

  /// Цвет границ тёмной темы
  static const Color darkBorder = Color(0xFF334155);

  // ============= EXTENDED NEUTRAL COLORS =============
  /// Контрастный фон светлой темы (для выделения)
  static const Color lightContrastBackground = Color(0xFFF8FAFC);

  /// Контрастный фон тёмной темы (для выделения)
  static const Color darkContrastBackground = Color(0xFF1E293B);

  /// Граница светлой темы (контрастная)
  static const Color lightContrastBorder = Color(0xFFE2E8F0);

  /// Граница тёмной темы (контрастная)
  static const Color darkContrastBorder = Color(0xFF475569);

  /// Вспомогательный текст (серый)
  static const Color tertiaryText = Color(0xFF94A3B8);

  /// Очень тёмный (для overlay)
  static const Color veryDark = Color(0xFF0F172A);

  /// Очень светлый (для наложений текста на тёмном)
  static const Color veryLight = Color(0xFFF1F5F9);

  /// Серый текст для вторичной информации
  static const Color grayText = Color(0xFF64748B);
}

// ============= THEME EXTENSION =============

/// Расширение темы для цветов, зависящих от светлоты/тёмности темы
/// 
/// Содержит все цвета, которые отличаются в светлой и тёмной темах.
/// Используется вместо проверки `isDarkMode` в коде.
/// 
/// Вместо:
/// ```dart
/// final bgColor = isDarkMode ? AppColors.darkBg : AppColors.lightBg;
/// ```
/// 
/// Используй:
/// ```dart
/// final colors = context.themeColors;
/// color: colors.backgroundColor;
/// ```

class AppColorsTheme extends ThemeExtension<AppColorsTheme> {
  const AppColorsTheme({
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.borderColor,
    required this.contrastBackgroundColor,
    required this.contrastBorderColor,
    required this.overlayColor,
  });

  /// Основной фоновый цвет
  final Color backgroundColor;

  /// Цвет поверхностей (cards, containers)
  final Color surfaceColor;

  /// Основной текст
  final Color textPrimaryColor;

  /// Вторичный текст
  final Color textSecondaryColor;

  /// Цвет границ
  final Color borderColor;

  /// Контрастный фон (для выделения)
  final Color contrastBackgroundColor;

  /// Контрастная граница
  final Color contrastBorderColor;

  /// Цвет для overlay/наложений
  final Color overlayColor;

  @override
  ThemeExtension<AppColorsTheme> copyWith({
    Color? backgroundColor,
    Color? surfaceColor,
    Color? textPrimaryColor,
    Color? textSecondaryColor,
    Color? borderColor,
    Color? contrastBackgroundColor,
    Color? contrastBorderColor,
    Color? overlayColor,
  }) {
    return AppColorsTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      textPrimaryColor: textPrimaryColor ?? this.textPrimaryColor,
      textSecondaryColor: textSecondaryColor ?? this.textSecondaryColor,
      borderColor: borderColor ?? this.borderColor,
      contrastBackgroundColor: contrastBackgroundColor ?? this.contrastBackgroundColor,
      contrastBorderColor: contrastBorderColor ?? this.contrastBorderColor,
      overlayColor: overlayColor ?? this.overlayColor,
    );
  }

  @override
  ThemeExtension<AppColorsTheme> lerp(ThemeExtension<AppColorsTheme>? other, double t) {
    if (other is! AppColorsTheme) {
      return this;
    }
    return AppColorsTheme(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t) ?? backgroundColor,
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t) ?? surfaceColor,
      textPrimaryColor: Color.lerp(textPrimaryColor, other.textPrimaryColor, t) ?? textPrimaryColor,
      textSecondaryColor: Color.lerp(textSecondaryColor, other.textSecondaryColor, t) ?? textSecondaryColor,
      borderColor: Color.lerp(borderColor, other.borderColor, t) ?? borderColor,
      contrastBackgroundColor: Color.lerp(contrastBackgroundColor, other.contrastBackgroundColor, t) ?? contrastBackgroundColor,
      contrastBorderColor: Color.lerp(contrastBorderColor, other.contrastBorderColor, t) ?? contrastBorderColor,
      overlayColor: Color.lerp(overlayColor, other.overlayColor, t) ?? overlayColor,
    );
  }

  /// Светлая тема
  static const AppColorsTheme light = AppColorsTheme(
    backgroundColor: AppColors.lightBackground,
    surfaceColor: AppColors.lightSurface,
    textPrimaryColor: AppColors.lightTextPrimary,
    textSecondaryColor: AppColors.lightTextSecondary,
    borderColor: AppColors.lightBorder,
    contrastBackgroundColor: AppColors.lightContrastBackground,
    contrastBorderColor: AppColors.lightContrastBorder,
    overlayColor: AppColors.veryLight,
  );

  /// Тёмная тема
  static const AppColorsTheme dark = AppColorsTheme(
    backgroundColor: AppColors.darkBackground,
    surfaceColor: AppColors.darkSurface,
    textPrimaryColor: AppColors.darkTextPrimary,
    textSecondaryColor: AppColors.darkTextSecondary,
    borderColor: AppColors.darkBorder,
    contrastBackgroundColor: AppColors.darkContrastBackground,
    contrastBorderColor: AppColors.darkContrastBorder,
    overlayColor: AppColors.veryDark,
  );
}

/// Вспомогательное расширение для удобного доступа к цветам темы
extension AppColorsThemeExtension on BuildContext {
  /// Получить цвета текущей темы
  /// 
  /// Использование:
  /// ```dart
  /// final colors = context.themeColors;
  /// Container(color: colors.backgroundColor)
  /// ```
  AppColorsTheme get themeColors =>
      Theme.of(this).extension<AppColorsTheme>() ?? AppColorsTheme.light;
}