import 'user_exception.dart';
import '../repositories/user_repository.dart';
import 'user_validator.dart';

class CreateUserProfileUseCase {
  CreateUserProfileUseCase(this._repository, [UserValidator? validator])
      : _validator = validator ?? UserValidator();

  final UserRepository _repository;
  final UserValidator _validator;

  Future<int> call({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
    double? weight,
  }) async {
    try {
      _validator.validateUserInput(
        name: name,
        birthDate: birthDate,
        height: height,
        weight: weight,
      );

      return await _repository.createUser(
        name: name.trim(),
        birthDate: birthDate,
        gender: gender,
        height: height,
        weight: weight,
      );
    } catch (e) {
      if (e is UserException) {
        rethrow;
      }
      throw UserException('Ошибка при создании профиля: $e');
    }
  }
}
