import 'package:flutter/material.dart';

/// Централизованная палитра всех цветов приложения
/// Используется обеими темами (светлой и тёмной)
class AppColors {
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const streakGlow = Color(0x5CFB7829);
  static const streakLavenderInk = Color(0xFF27163D);
  static const streakLilacInk = Color(0xFF2C123E);
  static const streakPeachInk = Color(0xFF481E21);
  static const streakAmberInk = Color(0xFF452005);
  static const streakScarletInk = Color(0xFF2E070D);
  static const streakRubyInk = Color(0xFFFFF2F7);
  static const Color gray400 = Color(0xFFBDBDBD);
  static const Color gray500 = Colors.grey;
  static const Color gray600 = Color(0xFF757575);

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
  static const Color darkAccent = Color(0xFFD2BFF8);
  static const Color darkOnAccent = Color(0xFF181121);

  /// Фоновый цвет тёмной темы
  static const Color darkBackground = Color(0xFF030303);

  /// Цвет поверхности тёмной темы
  static const Color darkSurface = Color(0xFF1A1A1E);

  /// Основной текст тёмной темы
  static const Color darkTextPrimary = Color(0xFFF0F0F2);

  /// Вторичный текст тёмной темы
  static const Color darkTextSecondary = Color(0xFFA2A2AD);

  /// Цвет границ тёмной темы
  static const Color darkBorder = Color(0xFF2C2C32);

  // ============= EXTENDED NEUTRAL COLORS =============
  /// Контрастный фон светлой темы (для выделения)
  static const Color lightContrastBackground = Color(0xFFF8FAFC);

  /// Контрастный фон тёмной темы (для выделения)
  static const Color darkContrastBackground = Color(0xFF101013);

  /// Граница светлой темы (контрастная)
  static const Color lightContrastBorder = Color(0xFFE2E8F0);

  /// Граница тёмной темы (контрастная)
  static const Color darkContrastBorder = Color(0xFF3B3B44);

  /// Вспомогательный текст (серый)
  static const Color tertiaryText = Color(0xFF94A3B8);

  /// Очень тёмный (для overlay)
  static const Color veryDark = Color(0xFF030303);

  /// Очень светлый (для наложений текста на тёмном)
  static const Color veryLight = Color(0xFFF1F5F9);

  /// Серый текст для вторичной информации
  static const Color grayText = Color(0xFF64748B);
}


class AppColorsTheme extends ThemeExtension<AppColorsTheme> {
  const AppColorsTheme({
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.borderColor,
    required this.contrastBackgroundColor,
    required this.contrastBorderColor,
    required this.accentColor,
    required this.onAccentColor,
    required this.successColor,
    required this.errorColor,
    required this.warningColor,
    required this.tertiaryTextColor,
    required this.mutedTextColor,
    required this.subtleTextColor,
    required this.metadataColor,
    required this.inactiveColor,
    required this.historyOverlayColor,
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

  final Color accentColor;

  bool get _isDark => backgroundColor.computeLuminance() < 0.5;
  Color get strengthLineColor => _isDark ? const Color(0xFFD9BAF9) : accentColor;
  Color get strengthPointColor => _isDark ? const Color(0xFFE2C9FB) : accentColor;
  Color get strengthGridColor => _isDark ? const Color(0xFF35323B) : contrastBorderColor;
  Color get strengthFillColor => _isDark ? const Color(0x33AA79E4) : accentColor.withAlpha(45);
  Color get strengthWatermarkColor => _isDark ? const Color(0xFF242429) : borderColor;
  Color get activityInactiveColor => _isDark ? const Color(0xFF25242C) : borderColor;
  Color get activityActiveColor => _isDark ? const Color(0xFFB492E3) : accentColor;
  Color get activityTodayColor => _isDark ? const Color(0xFFD5B9FC) : textPrimaryColor;
  Color get activityFutureColor => _isDark ? const Color(0xFF343139) : tertiaryTextColor;
  Color get activityLabelColor => _isDark ? const Color(0xFFAAA7B5) : textSecondaryColor;
  Color get activityButtonColor => _isDark ? const Color(0xFF242429) : borderColor;
  Color get activityPressedColor => _isDark ? const Color(0xFF34343B) : accentSurfaceColor;

  Color get edgeFadeColor => _isDark
      ? AppColors.black
      : backgroundColor;

  Color get accentSurfaceColor => accentColor.withAlpha(30);
  Color get accentBorderColor => accentColor.withAlpha(90);
  final Color onAccentColor;
  final Color successColor;
  final Color errorColor;
  final Color warningColor;
  final Color tertiaryTextColor;
  final Color mutedTextColor;
  final Color subtleTextColor;
  final Color metadataColor;
  final Color inactiveColor;
  final Color historyOverlayColor;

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
    Color? accentColor,
    Color? onAccentColor,
    Color? successColor,
    Color? errorColor,
    Color? warningColor,
    Color? tertiaryTextColor,
    Color? mutedTextColor,
    Color? subtleTextColor,
    Color? metadataColor,
    Color? inactiveColor,
    Color? historyOverlayColor,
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
      accentColor: accentColor ?? this.accentColor,
      onAccentColor: onAccentColor ?? this.onAccentColor,
      successColor: successColor ?? this.successColor,
      errorColor: errorColor ?? this.errorColor,
      warningColor: warningColor ?? this.warningColor,
      tertiaryTextColor: tertiaryTextColor ?? this.tertiaryTextColor,
      mutedTextColor: mutedTextColor ?? this.mutedTextColor,
      subtleTextColor: subtleTextColor ?? this.subtleTextColor,
      metadataColor: metadataColor ?? this.metadataColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      historyOverlayColor: historyOverlayColor ?? this.historyOverlayColor,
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
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
      onAccentColor: Color.lerp(onAccentColor, other.onAccentColor, t)!,
      successColor: Color.lerp(successColor, other.successColor, t)!,
      errorColor: Color.lerp(errorColor, other.errorColor, t)!,
      warningColor: Color.lerp(warningColor, other.warningColor, t)!,
      tertiaryTextColor: Color.lerp(tertiaryTextColor, other.tertiaryTextColor, t)!,
      mutedTextColor: Color.lerp(mutedTextColor, other.mutedTextColor, t)!,
      subtleTextColor: Color.lerp(subtleTextColor, other.subtleTextColor, t)!,
      metadataColor: Color.lerp(metadataColor, other.metadataColor, t)!,
      inactiveColor: Color.lerp(inactiveColor, other.inactiveColor, t)!,
      historyOverlayColor: Color.lerp(historyOverlayColor, other.historyOverlayColor, t)!,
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
    accentColor: AppColors.primaryIndigo,
    onAccentColor: AppColors.white,
    successColor: AppColors.successGreen,
    errorColor: AppColors.dangerRed,
    warningColor: AppColors.warningAmber,
    tertiaryTextColor: AppColors.tertiaryText,
    mutedTextColor: AppColors.grayText,
    subtleTextColor: AppColors.gray400,
    metadataColor: AppColors.gray600,
    inactiveColor: AppColors.gray500,
    historyOverlayColor: AppColors.darkContrastBackground,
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
    accentColor: AppColors.darkAccent,
    onAccentColor: AppColors.darkOnAccent,
    successColor: AppColors.successGreen,
    errorColor: AppColors.dangerRed,
    warningColor: AppColors.warningAmber,
    tertiaryTextColor: AppColors.darkTextSecondary,
    mutedTextColor: AppColors.darkTextSecondary,
    subtleTextColor: AppColors.gray400,
    metadataColor: AppColors.darkTextSecondary,
    inactiveColor: AppColors.gray500,
    historyOverlayColor: AppColors.veryDark,
    overlayColor: AppColors.veryDark,
  );
}

/// Вспомогательное расширение для удобного доступа к цветам темы
extension AppColorsThemeExtension on BuildContext {
  AppColorsTheme get themeColors =>
      Theme.of(this).extension<AppColorsTheme>() ?? AppColorsTheme.light;
}
