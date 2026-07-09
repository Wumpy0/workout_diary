import '../entities/user_entity.dart';
import 'user_exception.dart';
import '../repositories/user_repository.dart';
import 'user_validator.dart';

class UpdateUserProfileUseCase {
  UpdateUserProfileUseCase(this._repository, [UserValidator? validator])
      : _validator = validator ?? UserValidator();

  final UserRepository _repository;
  final UserValidator _validator;

  Future<void> call({
    required UserEntity updatedUser,
    int? userId,
  }) async {
    try {
      userId ??= updatedUser.userId;

      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      _validator.validateUserData(updatedUser);

      await _repository.updateUser(updatedUser);
    } catch (e) {
      if (e is UserException) {
        rethrow;
      }
      throw UserException('Ошибка при обновлении профиля: $e');
    }
  }
}
