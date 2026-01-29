/// Бизнес-логика для работы с упражнениями
/// 
/// Этот слой инкапсулирует сложную логику для работы с упражнениями.
/// Репозиторий предоставляет только данные, Use Cases добавляют логику.

import '../models/database/exercise_model.dart';
import '../repositories/exercise_repository.dart';

class ExerciseUseCases {
  final ExerciseRepository _exerciseRepository;

  ExerciseUseCases({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  /// Получить все упражнения для использования в UI
  Future<List<ExerciseModel>> getAllExercises() async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      
      // Бизнес-логика: сортируем по названию для улучшения UX
      exercises.sort((a, b) => a.name.compareTo(b.name));
      
      return exercises;
    } catch (e) {
      throw ExerciseException('Ошибка при загрузке упражнений: $e');
    }
  }

  /// Получить реактивный поток упражнений с фильтрацией
  /// 
  /// Возвращает Stream упражнений, отсортированных по названию.
  /// Используется для реактивного обновления списка в UI.
  Stream<List<ExerciseModel>> watchAllExercisesForUI() {
    return _exerciseRepository.watchAllExercises().map((exercises) {
      // Бизнес-логика: фильтруем и сортируем
      exercises.sort((a, b) => a.name.compareTo(b.name));
      return exercises;
    });
  }

  /// Получить упражнения по мышечной группе (с фильтрацией)
  Future<List<ExerciseModel>> getExercisesByMuscleGroup(String muscleGroup) async {
    try {
      if (muscleGroup.isEmpty) {
        throw ExerciseException('Мышечная группа не может быть пустой');
      }

      final exercises =
          await _exerciseRepository.getExercisesByMuscleGroup(muscleGroup);
      
      // Бизнес-логика: сортируем для лучшего UX
      exercises.sort((a, b) => a.name.compareTo(b.name));
      
      return exercises;
    } catch (e) {
      throw ExerciseException(
          'Ошибка при загрузке упражнений по группе: $e');
    }
  }

  /// Создать новое упражнение с валидацией
  Future<int> createNewExercise({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  }) async {
    try {
      // Валидация
      _validateExerciseInput(name, muscleGroup, type);

      // Бизнес-логика: очищаем входные данные
      final cleanName = name.trim();
      final cleanDescription = description?.trim();

      return await _exerciseRepository.createExercise(
        name: cleanName,
        muscleGroup: muscleGroup,
        type: type,
        description: cleanDescription,
      );
    } catch (e) {
      throw ExerciseException('Ошибка при создании упражнения: $e');
    }
  }

  /// Получить упражнение по ID с дополнительной проверкой
  Future<ExerciseModel?> getExerciseById(int exerciseId) async {
    try {
      if (exerciseId <= 0) {
        throw ExerciseException('ID упражнения должен быть положительным');
      }

      return await _exerciseRepository.getExerciseById(exerciseId);
    } catch (e) {
      throw ExerciseException('Ошибка при получении упражнения: $e');
    }
  }

  /// Удалить упражнение с проверкой
  Future<void> deleteExercise(int exerciseId) async {
    try {
      if (exerciseId <= 0) {
        throw ExerciseException('ID упражнения должен быть положительным');
      }

      await _exerciseRepository.deleteExercise(exerciseId);
    } catch (e) {
      throw ExerciseException('Ошибка при удалении упражнения: $e');
    }
  }

  /// Проверить существует ли упражнение по названию
  Future<bool> exerciseExists(String name) async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      return exercises.any((e) => e.name.toLowerCase() == name.toLowerCase());
    } catch (e) {
      throw ExerciseException('Ошибка при проверке упражнения: $e');
    }
  }

  /// Валидация входных данных упражнения
  void _validateExerciseInput(String name, String muscleGroup, String type) {
    if (name.isEmpty) {
      throw ExerciseException('Название упражнения не может быть пустым');
    }

    if (muscleGroup.isEmpty) {
      throw ExerciseException('Мышечная группа не может быть пустой');
    }

    if (type.isEmpty) {
      throw ExerciseException('Тип упражнения не может быть пустым');
    }

    if (name.length > 100) {
      throw ExerciseException(
          'Название упражнения не может быть длиннее 100 символов');
    }
  }
}

/// Кастомное исключение для ошибок упражнений
class ExerciseException implements Exception {
  final String message;

  ExerciseException(this.message);

  @override
  String toString() => message;
}
