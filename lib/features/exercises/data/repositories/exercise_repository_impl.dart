import '../../../../core/database/app_database.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/entities/exercise_search_criteria.dart';

/// Репозиторий для работы с упражнениями
///
/// Предоставляет методы для управления справочником упражнений.
/// Упражнения — это предопределённый набор, который можно расширять.
class ExerciseRepositoryImpl implements ExerciseRepository {
  final AppDatabase _database;

  ExerciseRepositoryImpl({required AppDatabase database})
      : _database = database;

  @override
  Stream<List<ExerciseEntity>> watchRecentExercises(
      {required int fallbackLimit}) {
    return _database.watchRecentExercises(fallbackLimit: fallbackLimit).map(
          (rows) => rows.map(_exerciseDataToEntity).toList(),
        );
  }

  /// Получить все упражнения
  @override
  Future<List<ExerciseEntity>> getAllExercises() async {
    final exercises = await _database.getAllExercises();
    return exercises.map(_exerciseDataToEntity).toList();
  }

  @override
  Stream<List<String>> watchExerciseMuscleGroups() {
    return _database.watchExerciseMuscleGroups();
  }

  @override
  Stream<List<String>> watchExerciseTypes() {
    return _database.watchExerciseTypes();
  }

  /// Получить упражнения по фильтру
  @override
  Stream<List<ExerciseEntity>> watchExercisesByCriteria(
      ExerciseSearchCriteria criteria) {
    return _database
        .watchExercisesByCriteria(
          query: criteria.query,
          muscleGroup: criteria.muscleGroup,
          type: criteria.type,
        )
        .map(
          (exercises) => exercises.map(_exerciseDataToEntity).toList(),
        );
  }

  /// Получить упражнение по ID
  @override
  Future<ExerciseEntity?> getExerciseById(int exerciseId) async {
    final exercise = await _database.getExerciseById(exerciseId);
    return exercise != null ? _exerciseDataToEntity(exercise) : null;
  }

  /// Получить упражнения по мышечной группе
  @override
  Future<List<ExerciseEntity>> getExercisesByMuscleGroup(
      String muscleGroup) async {
    final exercises = await _database.getExercisesByMuscleGroup(muscleGroup);
    return exercises.map(_exerciseDataToEntity).toList();
  }

  /// Создать новое упражнение
  @override
  Future<int> createExercise({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  }) {
    return _database.createExercise(
      name: name,
      muscleGroup: muscleGroup,
      type: type,
      description: description,
    );
  }

  /// Удалить упражнение
  @override
  Future<int> deleteExercise(int exerciseId) {
    return _database.deleteExercise(exerciseId);
  }

  ExerciseEntity _exerciseDataToEntity(ExerciseData data) {
    return ExerciseEntity(
      exerciseId: data.exerciseId,
      name: data.name,
      muscleGroup: data.muscleGroup,
      type: data.type,
      description: data.description,
      createdAt: data.createdAt,
    );
  }
}
