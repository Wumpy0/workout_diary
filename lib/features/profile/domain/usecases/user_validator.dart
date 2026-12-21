import '../entities/user_entity.dart';
import 'user_exception.dart';

class UserValidator {
  void validateUserInput({
    required String name,
    DateTime? birthDate,
    double? height,
    double? weight,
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

    _validateMeasurements(height, weight);
  }

  void _validateMeasurements(double? height, double? weight) {
    if (weight != null && (!weight.isFinite || weight <= 0)) {
      throw UserException('Вес должен быть больше нуля');
    }
    if (height != null && (!height.isFinite || height < 50 || height > 250)) {
      throw UserException('Рост должен быть от 50 до 250 см');
    }
  }

  void validateUserData(UserEntity user) {
    if (user.name.isEmpty) {
      throw UserException('Имя пользователя пусто');
    }
    _validateMeasurements(user.height, user.weight);
  }
}
