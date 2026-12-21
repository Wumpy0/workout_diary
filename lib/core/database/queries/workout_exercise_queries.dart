part of '../app_database.dart';

extension WorkoutExerciseQueries on AppDatabase {
  /// Получить все упражнения в тренировке
  Future<List<WorkoutExerciseData>> getExercisesInWorkout(int workoutId) =>
      (select(workoutExercises)
            ..where((we) => we.workoutId.equals(workoutId))
            ..orderBy([
              (we) =>
                  OrderingTerm(expression: we.order, mode: OrderingMode.asc),
              (we) => OrderingTerm(
                  expression: we.workoutExerciseId, mode: OrderingMode.asc),
            ]))
          .get();

  /// Получить все упражнения в тренировке (Stream)
  Stream<List<WorkoutExerciseData>> watchExercisesInWorkout(int workoutId) =>
      (select(workoutExercises)
            ..where((we) => we.workoutId.equals(workoutId))
            ..orderBy([
              (we) =>
                  OrderingTerm(expression: we.order, mode: OrderingMode.asc),
              (we) => OrderingTerm(
                  expression: we.workoutExerciseId, mode: OrderingMode.asc),
            ]))
          .watch();

  /// Создать связь упражнения с тренировкой
  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
  }) =>
      into(workoutExercises).insert(
        WorkoutExercisesCompanion.insert(
          workoutId: workoutId,
          exerciseId: exerciseId,
        ),
      );

  /// Удалить упражнение из тренировки
  Future<int> removeExerciseFromWorkout(int workoutExerciseId) =>
      (delete(workoutExercises)
            ..where((we) => we.workoutExerciseId.equals(workoutExerciseId)))
          .go();
}
