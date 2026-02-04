import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/settings_usecases.dart';

/// Provider для SettingsRepository
///
/// ВАЖНО: Должен быть переопределён в main() через ProviderScope.overrides
/// с экземпляром SettingsRepositoryImpl и инициализированным SharedPreferences.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw UnimplementedError(
    'settingsRepositoryProvider должен быть переопределён в main с инициализированным SharedPreferences',
  );
});

/// Provider для GetAppSettingsUseCase
final getAppSettingsUseCaseProvider = Provider<GetAppSettingsUseCase>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return GetAppSettingsUseCase(repository);
});

/// Provider для UpdateThemeModeUseCase
final updateThemeModeUseCaseProvider = Provider<UpdateThemeModeUseCase>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return UpdateThemeModeUseCase(repository);
});
