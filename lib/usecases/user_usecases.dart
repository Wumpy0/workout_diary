/// Бизнес-логика для работы с пользователем
/// 
/// Инкапсулирует логику создания, обновления и получения профиля пользователя.
/// Включает валидацию, трансформацию данных и бизнес-правила.

import '../models/database/user_model.dart';
import '../repositories/user_repository.dart';

class UserUseCases {
  final UserRepository _userRepository;

  UserUseCases({required UserRepository userRepository})
      : _userRepository = userRepository;

  /// Получить текущего пользователя по ID
  /// 
  /// Используется для инициализации профиля пользователя.
  Future<UserModel?> getCurrentUser(int userId) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      final user = await _userRepository.getUserById(userId);
      
      if (user == null) {
        return null;
      }

      // Бизнес-логика: валидируем полученные данные
      _validateUserData(user);

      return user;
    } catch (e) {
      throw UserException('Ошибка при получении пользователя: $e');
    }
  }

  /// Реактивный поток текущего пользователя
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

  /// Создать новый профиль пользователя
  /// 
  /// Валидирует все данные, проверяет уникальность email.
  /// Возвращает ID созданного пользователя.
  Future<int> createUserProfile({
    required String name,
    required String email,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) async {
    try {
      // Валидация входных данных
      _validateUserInput(name, email, birthDate, height);

      // Проверяем уникальность email
      final emailExists = await _emailExists(email);
      if (emailExists) {
        throw UserException('Пользователь с таким email уже существует');
      }

      // Создаём пользователя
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

  /// Обновить профиль пользователя
  /// 
  /// Валидирует данные и проверяет уникальность email если он меняется.
  Future<void> updateUserProfile({
    required int userId,
    required UserModel updatedUser,
  }) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      // Валидация обновленных данных
      _validateUserData(updatedUser);

      // Если меняется email - проверяем уникальность
      final currentUser = await _userRepository.getUserById(userId);
      if (currentUser != null && currentUser.email != updatedUser.email) {
        final emailExists = await _emailExists(updatedUser.email);
        if (emailExists) {
          throw UserException('Этот email уже используется');
        }
      }

      // Сохраняем обновлённый профиль
      await _userRepository.updateUser(updatedUser);
    } catch (e) {
      if (e is UserException) rethrow;
      throw UserException('Ошибка при обновлении профиля: $e');
    }
  }

  /// Получить статистику пользователя
  Future<UserStatistics> getUserStatistics(int userId) async {
    try {
      if (userId <= 0) {
        throw UserException('ID пользователя должен быть положительным');
      }

      final user = await _userRepository.getUserById(userId);
      if (user == null) {
        throw UserException('Пользователь не найден');
      }

      // Бизнес-логика: вычисляем статистику
      final accountAge = DateTime.now().difference(user.createdAt).inDays;
      final profileCompleteness = _calculateProfileCompleteness(user);

      return UserStatistics(
        accountAge: accountAge,
        profileCompleteness: profileCompleteness,
        hasAge: user.birthDate != null,
        hasHeight: user.height != null,
        hasGender: user.gender != null,
      );
    } catch (e) {
      throw UserException('Ошибка при получении статистики: $e');
    }
  }

  /// Проверить валидность профиля (полный или нет)
  Future<bool> isProfileComplete(int userId) async {
    try {
      final user = await _userRepository.getUserById(userId);
      if (user == null) return false;

      // Бизнес-правило: профиль полный если заполнены основные данные
      return user.birthDate != null && user.height != null;
    } catch (e) {
      throw UserException('Ошибка при проверке профиля: $e');
    }
  }

  /// Обновить отдельное поле пользователя
  /// Используется для частичного обновления (имя, email, возраст и т.д.)
  /// Возвращает обновленные данные
  Future<UserModel> updateUserField(
    String fieldName,
    dynamic value,
    UserModel currentUser,
  ) async {
    try {
      // Строим обновленную модель на основе поля
      UserModel updatedModel = currentUser;

      switch (fieldName) {
        case 'name':
          if (value is String && value.isEmpty) {
            throw UserException('Имя не может быть пустым');
          }
          updatedModel = currentUser.copyWith(name: value as String);
          break;
        case 'email':
          if (value is String) {
            if (!_isValidEmail(value)) {
              throw UserException('Некорректный формат email');
            }
            // Проверяем что новый email не используется другим пользователем
            final otherExists = await _emailExists(value);
            if (otherExists && value != currentUser.email) {
              throw UserException('Этот email уже используется');
            }
          }
          updatedModel = currentUser.copyWith(email: value as String);
          break;
        case 'birthDate':
          updatedModel = currentUser.copyWith(birthDate: value as DateTime?);
          break;
        case 'gender':
          updatedModel = currentUser.copyWith(gender: value as String?);
          break;
        case 'height':
          updatedModel = currentUser.copyWith(height: value as double?);
          break;
        default:
          throw UserException('Неизвестное поле: $fieldName');
      }

      // Теперь сохраняем обновленные данные
      await updateUserProfile(
        userId: currentUser.userId,
        updatedUser: updatedModel,
      );

      return updatedModel;
    } catch (e) {
      if (e is UserException) rethrow;
      throw UserException('Ошибка при обновлении поля: $e');
    }
  }

  /// Форматировать дату для отображения в UI
  String formatDateForUI(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PRIVATE VALIDATION METHODS
  // ──────────────────────────────────────────────────────────────────────────

  /// Полная валидация входных данных
  void _validateUserInput(
    String name,
    String email,
    DateTime? birthDate,
    double? height,
  ) {
    // Валидация имени
    if (name.trim().isEmpty) {
      throw UserException('Имя не может быть пустым');
    }
    if (name.length < 2 || name.length > 100) {
      throw UserException('Имя должно быть от 2 до 100 символов');
    }

    // Валидация email
    if (!_isValidEmail(email)) {
      throw UserException('Некорректный формат email');
    }

    // Валидация даты рождения
    if (birthDate != null) {
      final age = DateTime.now().year - birthDate.year;
      if (age < 10 || age > 120) {
        throw UserException('Возраст должен быть от 10 до 120 лет');
      }
    }

    // Валидация роста
    if (height != null && (height < 100 || height > 250)) {
      throw UserException('Рост должен быть от 100 до 250 см');
    }
  }

  /// Валидация данных пользователя
  void _validateUserData(UserModel user) {
    if (user.name.isEmpty) {
      throw UserException('Имя пользователя не может быть пустым');
    }
  }

  /// Проверить валидность формата email
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email.toLowerCase());
  }

  /// Проверить существует ли email
  Future<bool> _emailExists(String email) async {
    try {
      final allUsers = await _userRepository.watchAllUsers().first;
      return allUsers.any((u) => u.email.toLowerCase() == email.toLowerCase());
    } catch (e) {
      // В случае ошибки предполагаем что email может существовать
      return true;
    }
  }

  /// Вычислить полноту профиля (в процентах)
  int _calculateProfileCompleteness(UserModel user) {
    int completeness = 50; // Имя и email = 50%

    if (user.birthDate != null) completeness += 15;
    if (user.height != null) completeness += 15;
    if (user.gender != null) completeness += 20;

    return completeness;
  }
}

/// Статистика пользователя
class UserStatistics {
  final int accountAge; // в днях
  final int profileCompleteness; // в процентах 0-100
  final bool hasAge;
  final bool hasHeight;
  final bool hasGender;

  UserStatistics({
    required this.accountAge,
    required this.profileCompleteness,
    required this.hasAge,
    required this.hasHeight,
    required this.hasGender,
  });

  /// Профиль считается минимально заполненным если есть возраст и рост
  bool get isMinimallyComplete => hasAge && hasHeight;

  /// Профиль считается полностью заполненным если все данные есть
  bool get isFullyComplete => hasAge && hasHeight && hasGender;
}

/// Кастомное исключение для ошибок пользователя
class UserException implements Exception {
  final String message;

  UserException(this.message);

  @override
  String toString() => message;
}
