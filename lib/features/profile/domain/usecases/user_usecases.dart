import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class UserUseCases {
  final UserRepository _userRepository;

  UserUseCases({required UserRepository userRepository})
      : _userRepository = userRepository;

  Future<UserEntity?> getCurrentUser() async {
    try {
      final user = await _userRepository.getCurrentUser();

      return user;
    } catch (e) {
      throw UserException('Ошибка при получении текущего пользователя: $e');
    }
  }

  Future<UserEntity?> getUserById(int userId) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      final user = await _userRepository.getUserById(userId);
      
      if (user == null) {
        return null;
      }

      _validateUserData(user);

      return user;
    } catch (e) {
      throw UserException('Ошибка при получении пользователя: $e');
    }
  }

  Stream<UserEntity?> watchCurrentUser(int userId) {
    return _userRepository.watchAllUsers().map((users) {
      try {
        final user = users.firstWhere((u) => u.userId == userId);
        _validateUserData(user);
        return user;
      } catch (e) {
        return null;
      }
    });
  }

  Future<int> createUserProfile({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) async {
    try {
      _validateUserInput(name, birthDate, height);

      final userId = await _userRepository.createUser(
        name: name.trim(),
        birthDate: birthDate,
        gender: gender,
        height: height,
      );

      return userId;
    } catch (e) {
      if (e is UserException) rethrow;
      throw UserException('Ошибка при создании профиля: $e');
    }
  }

  Future<void> updateUserProfile({
    required UserEntity updatedUser,
    int? userId,
  }) async {
    try {
      userId ??= updatedUser.userId;

      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      _validateUserData(updatedUser);

      await _userRepository.updateUser(updatedUser);
    } catch (e) {
      if (e is UserException) rethrow;
      throw UserException('Ошибка при обновлении профиля: $e');
    }
  }

  Future<void> deleteUserProfile(int userId) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      await _userRepository.deleteUser(userId);
    } catch (e) {
      throw UserException('Ошибка при удалении профиля: $e');
    }
  }

  Future<void> updateUserField({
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

      final user = await _userRepository.getUserById(userId);
      if (user == null) {
        throw UserException('Пользователь не найден');
      }

      final updatedUser = _updateUserFieldInternal(user, fieldName, fieldValue);
      await _userRepository.updateUser(updatedUser);
    } catch (e) {
      if (e is UserException) rethrow;
      throw UserException('Ошибка при обновлении поля: $e');
    }
  }

  void _validateUserInput(
    String name,
    DateTime? birthDate,
    double? height,
  ) {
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

  void _validateUserData(UserEntity user) {
    if (user.name.isEmpty) {
      throw UserException('Имя пользователя пусто');
    }
  }

  UserEntity _updateUserFieldInternal(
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

class UserException implements Exception {
  final String message;

  UserException(this.message);

  @override
  String toString() => message;
}
