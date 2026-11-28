import '../entities/workout_entity.dart';

abstract class WorkoutRepository {
  /// Получить все тренировки пользователя
  Future<List<WorkoutEntity>> getWorkouts();

  /// Получить все тренировки пользователя (Stream)
  Stream<List<WorkoutEntity>> watchWorkouts();

  /// Получить тренировку по ID
  Future<WorkoutEntity?> getWorkoutById(int workoutId);

  /// Получить тренировки за конкретный период
  Future<List<WorkoutEntity>> getWorkoutsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Получить текущую (активную) тренировку пользователя
  Future<WorkoutEntity?> getCurrentWorkout();

  /// Создать новую тренировку
  Future<int> createWorkout({
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  });

  /// Обновить тренировку
  Future<bool> updateWorkout(WorkoutEntity workout);

  /// Удалить тренировку
  Future<int> deleteWorkout(int workoutId);

  /// Получить завершённые тренировки пользователя
  Future<List<WorkoutEntity>> getCompletedWorkouts();

  /// Получить завершённые тренировки пользователя (Stream)
  Stream<List<WorkoutEntity>> watchCompletedWorkouts();

  /// Получить завершённые тренировки за конкретный период
  Future<List<WorkoutEntity>> getCompletedWorkoutsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  });
}
