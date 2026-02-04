import 'package:flutter/material.dart';

import '../entities/app_settings_entity.dart';

/// Абстрактный репозиторий для работы с настройками
/// 
/// Определяет контракт для всех операций с настройками приложения.
/// Реализация находится в data/repositories.
abstract class SettingsRepository {
  /// Получить текущие настройки
  Future<AppSettingsEntity> getSettings();

  /// Сохранить режим темы
  Future<void> saveThemeMode(ThemeMode themeMode);
}
