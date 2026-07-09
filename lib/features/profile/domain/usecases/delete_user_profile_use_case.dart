import 'user_exception.dart';
import '../repositories/user_repository.dart';

class DeleteUserProfileUseCase {
  DeleteUserProfileUseCase(this._repository);

  final UserRepository _repository;

  Future<void> call(int userId) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      await _repository.deleteUser(userId);
    } catch (e) {
      throw UserException('Ошибка при удалении профиля: $e');
    }
  }
}
