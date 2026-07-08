import '../entities/workout_entity.dart';

abstract class WorkoutRepository {
  /// Получить все тренировки пользователя
  Future<List<WorkoutEntity>> getWorkoutsByUserId(int userId);

  /// Получить все тренировки пользователя (Stream)
  Stream<List<WorkoutEntity>> watchWorkoutsByUserId(int userId);

  /// Получить тренировку по ID
  Future<WorkoutEntity?> getWorkoutById(int workoutId);

  /// Получить тренировки за конкретный период
  Future<List<WorkoutEntity>> getWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Получить текущую (активную) тренировку пользователя
  Future<WorkoutEntity?> getCurrentWorkout(int userId);

  /// Создать новую тренировку
  Future<int> createWorkout({
    required int userId,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  });

  /// Обновить тренировку
  Future<bool> updateWorkout(WorkoutEntity workout);

  /// Удалить тренировку
  Future<int> deleteWorkout(int workoutId);

  /// Получить завершённые тренировки пользователя
  Future<List<WorkoutEntity>> getCompletedWorkouts(int userId);

  /// Получить завершённые тренировки пользователя (Stream)
  Stream<List<WorkoutEntity>> watchCompletedWorkouts(int userId);

  /// Получить завершённые тренировки за конкретный период
  Future<List<WorkoutEntity>> getCompletedWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  });
}
