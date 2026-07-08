/// Сервис для валидации данных приложения
/// 
/// Централизованное место для всех правил валидации.
/// Используется репозиториями и use cases для проверки входных данных.
class ValidationService {
  // ══════════════════════════════════════════════════════════════════
  // EXERCISE VALIDATION
  // ══════════════════════════════════════════════════════════════════

  /// Валидировать входные данные упражнения
  static String? validateExerciseName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Название упражнения не может быть пустым';
    }
    if (name.trim().length < 2) {
      return 'Название упражнения должно содержать минимум 2 символа';
    }
    if (name.length > 100) {
      return 'Название упражнения не может быть длиннее 100 символов';
    }
    return null;
  }

  static String? validateMuscleGroup(String? muscleGroup) {
    if (muscleGroup == null || muscleGroup.isEmpty) {
      return 'Мышечная группа не может быть пустой';
    }
    if (muscleGroup.trim().length < 2) {
      return 'Мышечная группа должна содержать минимум 2 символа';
    }
    if (muscleGroup.length > 50) {
      return 'Мышечная группа не может быть длиннее 50 символов';
    }
    return null;
  }

  static String? validateExerciseType(String? type) {
    if (type == null || type.isEmpty) {
      return 'Тип упражнения не может быть пустым';
    }
    if (type.trim().length < 2) {
      return 'Тип упражнения должен содержать минимум 2 символа';
    }
    if (type.length > 50) {
      return 'Тип упражнения не может быть длиннее 50 символов';
    }
    return null;
  }

  // ══════════════════════════════════════════════════════════════════
  // USER VALIDATION
  // ══════════════════════════════════════════════════════════════════

  /// Валидировать имя пользователя
  static String? validateUserName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Имя не может быть пустым';
    }
    if (name.trim().length < 2) {
      return 'Имя должно содержать минимум 2 символа';
    }
    if (name.length > 50) {
      return 'Имя не может быть длиннее 50 символов';
    }
    return null;
  }

  /// Валидировать email
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email не может быть пустым';
    }
    
    // Простая проверка email с помощью regex
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Введите корректный email адрес';
    }
    
    return null;
  }

  /// Валидировать рост
  static String? validateHeight(double? height) {
    if (height == null) return null; // Опциональное поле
    
    if (height <= 0) {
      return 'Рост должен быть больше нуля';
    }
    if (height > 250) {
      return 'Рост не может быть больше 250 см';
    }
    if (height < 50) {
      return 'Рост не может быть меньше 50 см';
    }
    
    return null;
  }

  // ══════════════════════════════════════════════════════════════════
  // WORKOUT VALIDATION
  // ══════════════════════════════════════════════════════════════════

  /// Валидировать вес в подходе
  static String? validateSetWeight(double? weight) {
    if (weight == null || weight < 0) {
      return 'Вес должен быть положительным числом';
    }
    if (weight > 1000) {
      return 'Вес не может быть больше 1000 кг';
    }
    return null;
  }

  /// Валидировать количество повторений
  static String? validateSetReps(int? reps) {
    if (reps == null || reps <= 0) {
      return 'Количество повторений должно быть больше нуля';
    }
    if (reps > 10000) {
      return 'Количество повторений не может быть больше 10000';
    }
    return null;
  }

  /// Валидировать время отдыха (в секундах)
  static String? validateRestTime(int? restTime) {
    if (restTime == null || restTime < 0) {
      return 'Время отдыха не может быть отрицательным';
    }
    if (restTime > 36000) {
      return 'Время отдыха не может быть больше 10 часов';
    }
    return null;
  }

  // ══════════════════════════════════════════════════════════════════
  // HELPER METHODS
  // ══════════════════════════════════════════════════════════════════

  /// Проверить есть ли ошибки валидации
  static bool hasErrors(List<String?> errors) {
    return errors.any((error) => error != null);
  }

  /// Получить первую ошибку из списка
  static String? getFirstError(List<String?> errors) {
    return errors.firstWhere((error) => error != null, orElse: () => null);
  }
}
