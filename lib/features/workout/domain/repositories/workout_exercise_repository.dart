import '../entities/workout_exercise_entity.dart';

abstract class WorkoutExerciseRepository {
  /// Получить ID и метаданные упражнений в тренировке
  /// (БЕЗ Exercise данных и Sets - только для базовых операций)
  Future<List<WorkoutExerciseEntity>> getExercisesInWorkout(int workoutId);

  /// Получить ID и метаданные упражнений в тренировке (Stream)
  Stream<List<WorkoutExerciseEntity>> watchExercisesInWorkout(int workoutId);

  /// Добавить упражнение к тренировке
  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
    String? notes,
  });

  /// Удалить упражнение из тренировки
  Future<int> removeExerciseFromWorkout(int workoutExerciseId);
}