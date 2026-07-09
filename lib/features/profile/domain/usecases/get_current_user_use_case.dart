import '../entities/user_entity.dart';
import 'user_exception.dart';
import '../repositories/user_repository.dart';

class GetCurrentUserUseCase {
  GetCurrentUserUseCase(this._repository);

  final UserRepository _repository;

  Future<UserEntity?> call() async {
    try {
      return await _repository.getCurrentUser();
    } catch (e) {
      throw UserException('Ошибка при получении текущего пользователя: $e');
    }
  }
}
