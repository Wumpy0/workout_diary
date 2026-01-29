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
}
