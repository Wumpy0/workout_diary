import 'package:flutter/material.dart';

import '../../domain/repositories/settings_repository.dart';

class UpdateThemeModeUseCase {
  const UpdateThemeModeUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(ThemeMode themeMode) => _repository.saveThemeMode(themeMode);
}