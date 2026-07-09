import '../entities/user_entity.dart';
import 'user_exception.dart';
import '../repositories/user_repository.dart';
import 'user_validator.dart';

class GetUserByIdUseCase {
  GetUserByIdUseCase(this._repository, [UserValidator? validator])
      : _validator = validator ?? UserValidator();

  final UserRepository _repository;
  final UserValidator _validator;

  Future<UserEntity?> call(int userId) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      final user = await _repository.getUserById(userId);

      if (user == null) {
        return null;
      }

      _validator.validateUserData(user);

      return user;
    } catch (e) {
      throw UserException('Ошибка при получении пользователя: $e');
    }
  }
}
