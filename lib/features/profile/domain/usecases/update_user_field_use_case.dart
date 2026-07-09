import '../entities/user_entity.dart';
import 'user_exception.dart';
import '../repositories/user_repository.dart';
import 'user_validator.dart';

class UpdateUserFieldUseCase {
  UpdateUserFieldUseCase(
    this._repository, [
    UserValidator? validator,
    UserFieldUpdater? fieldUpdater,
  ])  : _validator = validator ?? UserValidator(),
        _fieldUpdater = fieldUpdater ?? UserFieldUpdater();

  final UserRepository _repository;
  final UserValidator _validator;
  final UserFieldUpdater _fieldUpdater;

  Future<void> call({
    required int userId,
    required String fieldName,
    required dynamic fieldValue,
  }) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      if (fieldName.isEmpty) {
        throw UserException('Имя поля не может быть пустым');
      }

      final user = await _repository.getUserById(userId);
      if (user == null) {
        throw UserException('Пользователь не найден');
      }

      final updatedUser = _fieldUpdater.updateField(user, fieldName, fieldValue);
      _validator.validateUserData(updatedUser);
      await _repository.updateUser(updatedUser);
    } catch (e) {
      if (e is UserException) {
        rethrow;
      }
      throw UserException('Ошибка при обновлении поля: $e');
    }
  }
}

class UserFieldUpdater {
  UserEntity updateField(
    UserEntity user,
    String fieldName,
    dynamic fieldValue,
  ) {
    switch (fieldName.toLowerCase()) {
      case 'name':
        return user.copyWith(name: fieldValue as String);
      case 'birthdate':
        return user.copyWith(birthDate: fieldValue as DateTime?);
      case 'gender':
        return user.copyWith(gender: fieldValue as String?);
      case 'height':
        return user.copyWith(height: fieldValue as double?);
      default:
        throw UserException('Неизвестное поле: $fieldName');
    }
  }
}