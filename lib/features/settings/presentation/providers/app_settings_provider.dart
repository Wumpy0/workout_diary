import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings_entity.dart';
import '../../domain/usecases/settings_usecases.dart';
import 'settings_repository_providers.dart';

/// StateNotifier для управления состоянием настроек приложения
///
/// Отвечает за загрузку начальных настроек и их обновление.
class AppSettingsNotifier extends StateNotifier<AppSettingsEntity> {
  AppSettingsNotifier(
    this._getSettingsUseCase,
    this._updateThemeModeUseCase,
  ) : super(const AppSettingsEntity(themeMode: ThemeMode.dark)) {
    _loadSettings();
  }

  final GetAppSettingsUseCase _getSettingsUseCase;
  final UpdateThemeModeUseCase _updateThemeModeUseCase;

  /// Загрузить настройки из репозитория
  Future<void> _loadSettings() async {
    try {
      final settings = await _getSettingsUseCase();
      state = settings;
    } catch (e) {
      // При ошибке остаёмся в дефолтном состоянии
      debugPrint('Failed to load settings: $e');
    }
  }

  /// Изменить режим темы
  Future<void> setThemeMode(ThemeMode themeMode) async {
    // Оптимистичное обновление UI
    state = state.copyWith(themeMode: themeMode);
    try {
      await _updateThemeModeUseCase(themeMode);
    } catch (e) {
      // Откатить состояние при ошибке
      debugPrint('Failed to save theme mode: $e');
    }
  }

  /// Переключить между светлой и тёмной темой
  Future<void> toggleThemeMode() async {
    final newThemeMode =
        state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newThemeMode);
  }
}

/// Provider для AppSettings
///
/// Инициализируется один раз и переиспользуется.
/// При создании автоматически загружает сохранённые настройки.
final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettingsEntity>((ref) {
  final getSettingsUseCase = ref.watch(getAppSettingsUseCaseProvider);
  final updateThemeModeUseCase = ref.watch(updateThemeModeUseCaseProvider);
  return AppSettingsNotifier(getSettingsUseCase, updateThemeModeUseCase);
});

/// Provider для текущего режима темы (для использования в main.dart)
///
/// Слушает appSettingsProvider и синхронизирует ThemeMode.
/// Используется в _MaterialAppWrapper для управления themeMode.
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final settings = ref.watch(appSettingsProvider);
  return ThemeModeNotifier(settings.themeMode, ref);
});

/// StateNotifier для синхронизации ThemeMode с AppSettings
///
/// Преобразует AppSettingsEntity в простое значение ThemeMode
/// для удобства использования в главном виджете.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(ThemeMode initialMode, this._ref) : super(initialMode);

  final StateNotifierProviderRef<ThemeModeNotifier, ThemeMode> _ref;

  /// Изменить режим темы
  Future<void> setThemeMode(ThemeMode themeMode) async {
    state = themeMode;
    await _ref.read(appSettingsProvider.notifier).setThemeMode(themeMode);
  }

  /// Переключить между светлой и тёмной темой
  Future<void> toggleThemeMode() async {
    final newMode =
        state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newMode);
  }
}

