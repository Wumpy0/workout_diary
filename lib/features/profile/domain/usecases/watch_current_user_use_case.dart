import '../entities/user_entity.dart';
import 'user_exception.dart';
import '../repositories/user_repository.dart';
import 'user_validator.dart';

class WatchCurrentUserUseCase {
  WatchCurrentUserUseCase(this._repository, [UserValidator? validator])
      : _validator = validator ?? UserValidator();

  final UserRepository _repository;
  final UserValidator _validator;

  Stream<UserEntity?> call(int userId) {
    return _repository.watchAllUsers().map((users) {
      try {
        final user = users.firstWhere((u) => u.userId == userId);
        _validator.validateUserData(user);
        return user;
      } catch (e) {
        if (e is UserException) {
          return null;
        }
        return null;
      }
    });
  }
}
