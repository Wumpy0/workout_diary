import '../entities/user_entity.dart';
import 'user_exception.dart';

class UserValidator {
  void validateUserInput({
    required String name,
    DateTime? birthDate,
    double? height,
  }) {
    if (name.isEmpty) {
      throw UserException('Имя не может быть пустым');
    }

    if (name.length > 100) {
      throw UserException('Имя не может быть длиннее 100 символов');
    }

    if (birthDate != null && birthDate.isAfter(DateTime.now())) {
      throw UserException('Дата рождения не может быть в будущем');
    }

    if (height != null && (height < 50 || height > 250)) {
      throw UserException('Рост должен быть от 50 до 250 см');
    }
  }

  void validateUserData(UserEntity user) {
    if (user.name.isEmpty) {
      throw UserException('Имя пользователя пусто');
    }
  }
}
