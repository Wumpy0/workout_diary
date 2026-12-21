import '../entities/workout_entity.dart';
import '../entities/workout_strength_input.dart';

abstract class WorkoutRepository {
  /// Завершённые тренировки в порядке createdAt, workoutId.
  Stream<List<WorkoutStrengthInput>> watchWorkoutStrengthInputs();

  /// Получить все тренировки пользователя
  Future<List<WorkoutEntity>> getWorkouts();

  /// Получить все тренировки пользователя (Stream)
  Stream<List<WorkoutEntity>> watchWorkouts();

  /// Получить тренировку по ID
  Future<WorkoutEntity?> getWorkoutById(int workoutId);

  /// Полная тренировка с данными каталога и подходами.
  Future<WorkoutEntity?> getWorkoutWithDetails(int workoutId);

  Stream<WorkoutEntity?> watchCurrentWorkoutWithDetails();

  /// Завершённые тренировки с упражнениями и подходами за интервал [start, end).
  Stream<List<WorkoutEntity>> watchCompletedWorkoutsWithDetails(
      DateTime start, DateTime end);

  /// Получить тренировки за конкретный период
  Future<List<WorkoutEntity>> getWorkoutsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Получить текущую (активную) тренировку пользователя
  Future<WorkoutEntity?> getCurrentWorkout();

  /// Атомарно добавляет упражнение и подход. Возвращает ID подхода.
  Future<int> addExerciseWithFirstSet({
    required int? workoutId,
    required int exerciseId,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  });

  /// Создать новую тренировку
  Future<int> createWorkout({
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
}
