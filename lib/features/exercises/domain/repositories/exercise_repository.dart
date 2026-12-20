import '../entities/exercise_entity.dart';

import '../entities/exercise_search_criteria.dart';

/// Абстрактный репозиторий для работы с упражнениями
/// Определяет контракт для data слоя
abstract class ExerciseRepository {
  Stream<List<ExerciseEntity>> watchRecentExercises(
      {required int fallbackLimit});

  /// Получить все упражнения
  Future<List<ExerciseEntity>> getAllExercises();

  /// Отсортированные уникальные значения групп мышц
  Stream<List<String>> watchExerciseMuscleGroups();

  /// Отсортированные уникальные значения типов упражнений
  Stream<List<String>> watchExerciseTypes();

  /// Получить упражнения по фильтру
  Stream<List<ExerciseEntity>> watchExercisesByCriteria(
      ExerciseSearchCriteria criteria);

  /// Получить упражнения по группе мышц
  Future<List<ExerciseEntity>> getExercisesByMuscleGroup(String muscleGroup);

  /// Получить упражнение по ID
  Future<ExerciseEntity?> getExerciseById(int exerciseId);

  /// Создать новое упражнение
  Future<int> createExercise({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  });

  /// Удалить упражнение по ID
  Future<void> deleteExercise(int exerciseId);
}
