import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class UserUseCases {
  final UserRepository _userRepository;

  UserUseCases({required UserRepository userRepository})
      : _userRepository = userRepository;

  Future<UserModel?> getCurrentUser(int userId) async {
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

  Stream<UserModel?> watchCurrentUser(int userId) {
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
    required String email,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) async {
    try {
      _validateUserInput(name, email, birthDate, height);

      final emailExists = await _emailExists(email);
      if (emailExists) {
        throw UserException('Пользователь с таким email уже существует');
      }

      final userId = await _userRepository.createUser(
        name: name.trim(),
        email: email.trim().toLowerCase(),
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
    required int userId,
    required UserModel updatedUser,
  }) async {
    try {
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

  Future<UserModel?> getUserByEmail(String email) async {
    try {
      if (email.isEmpty) {
        throw UserException('Email не может быть пустым');
      }

      return await _userRepository.getUserByEmail(email);
    } catch (e) {
      throw UserException('Ошибка при получении пользователя по email: $e');
    }
  }

  Future<bool> emailExists(String email) async {
    return await _emailExists(email);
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

  Future<bool> _emailExists(String email) async {
    try {
      final user = await _userRepository.getUserByEmail(email);
      return user != null;
    } catch (e) {
      return false;
    }
  }

  void _validateUserInput(
    String name,
    String email,
    DateTime? birthDate,
    double? height,
  ) {
    if (name.isEmpty) {
      throw UserException('Имя не может быть пустым');
    }

    if (email.isEmpty) {
      throw UserException('Email не может быть пустым');
    }

    if (!_isValidEmail(email)) {
      throw UserException('Email имеет неверный формат');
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

  void _validateUserData(UserModel user) {
    if (user.name.isEmpty) {
      throw UserException('Имя пользователя пусто');
    }

    if (user.email.isEmpty) {
      throw UserException('Email пользователя пуст');
    }
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  UserModel _updateUserFieldInternal(
    UserModel user,
    String fieldName,
    dynamic fieldValue,
  ) {
    switch (fieldName.toLowerCase()) {
      case 'name':
        return user.copyWith(name: fieldValue as String);
      case 'email':
        return user.copyWith(email: fieldValue as String);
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
