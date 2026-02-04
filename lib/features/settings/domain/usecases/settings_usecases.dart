import 'package:flutter/material.dart';

import '../../domain/entities/app_settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';

/// Use case: Получить текущие настройки
/// 
/// Извлекает настройки приложения из репозитория.
class GetAppSettingsUseCase {
  const GetAppSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<AppSettingsEntity> call() => _repository.getSettings();
}

/// Use case: Изменить режим темы
/// 
/// Обновляет режим темы и сохраняет его.
class UpdateThemeModeUseCase {
  const UpdateThemeModeUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(ThemeMode themeMode) => _repository.saveThemeMode(themeMode);
}
