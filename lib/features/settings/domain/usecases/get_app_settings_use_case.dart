import '../../domain/entities/app_settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';

class GetAppSettingsUseCase {
  const GetAppSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<AppSettingsEntity> call() => _repository.getSettings();
}