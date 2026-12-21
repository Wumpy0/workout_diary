part of '../app_database.dart';

extension SetQueries on AppDatabase {
  /// Получить все подходы упражнения
  Future<List<SetData>> getSetsForExercise(int workoutExerciseId) =>
      (select(sets)
            ..where((s) => s.workoutExerciseId.equals(workoutExerciseId))
            ..orderBy([
              (s) => OrderingTerm(expression: s.order, mode: OrderingMode.asc),
              (s) => OrderingTerm(expression: s.setId, mode: OrderingMode.asc),
            ]))
          .get();

  /// Получить все подходы упражнения (Stream)
  Stream<List<SetData>> watchSetsForExercise(int workoutExerciseId) =>
      (select(sets)
            ..where((s) => s.workoutExerciseId.equals(workoutExerciseId))
            ..orderBy([
              (s) => OrderingTerm(expression: s.order, mode: OrderingMode.asc),
              (s) => OrderingTerm(expression: s.setId, mode: OrderingMode.asc),
            ]))
          .watch();

  /// Добавить подход
  Future<int> addSet({
    required int workoutExerciseId,
    double? weight,
    int? reps,
    int? restTime,
    String? notes,
  }) {
    return into(sets).insert(
      SetsCompanion(
        workoutExerciseId: Value(workoutExerciseId),
        weight: weight != null ? Value(weight) : const Value.absent(),
        reps: reps != null ? Value(reps) : const Value.absent(),
        restTime: Value(restTime ?? 60),
        notes: Value(notes ?? ''),
      ),
    );
  }

  /// Обновить подход
  Future<bool> updateSet(SetData set) {
    return updateSetDetails(
      setId: set.setId,
      weight: set.weight,
      reps: set.reps,
      restTime: set.restTime,
      notes: set.notes,
    );
  }

  Future<bool> updateSetDetails({
    required int setId,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  }) async {
    final rowsAffected =
        await (update(sets)..where((s) => s.setId.equals(setId))).write(
      SetsCompanion(
        weight: Value(weight),
        reps: Value(reps),
        restTime: Value(restTime),
        notes: Value(notes),
      ),
    );
    return rowsAffected > 0;
  }

  Future<int> deleteSet(int setId) =>
      (delete(sets)..where((s) => s.setId.equals(setId))).go();
}
