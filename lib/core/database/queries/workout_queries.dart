part of '../app_database.dart';

extension WorkoutQueries on AppDatabase {
  /// Получить тренировку по ID
  Future<WorkoutData?> getWorkoutById(int workoutId) =>
      (select(workouts)..where((w) => w.workoutId.equals(workoutId)))
          .getSingleOrNull();

  /// Получить тренировки за конкретный период
  Future<List<WorkoutData>> getWorkoutsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return (select(workouts)
          ..where((w) => w.createdAt.isBetweenValues(startDate, endDate)))
        .get();
  }

  Stream<List<DateTime>> watchCompletedWorkoutDates() {
    final query = selectOnly(workouts)
      ..addColumns([workouts.createdAt])
      ..where(workouts.completedAt.isNotNull());
    return query.map((row) => row.read(workouts.createdAt)!).watch();
  }

  /// Последняя незавершённая тренировка.
  Future<WorkoutData?> getCurrentWorkout() => (select(workouts)
        ..where((w) => w.completedAt.isNull())
        ..orderBy([
          (w) => OrderingTerm.desc(w.createdAt),
          (w) => OrderingTerm.desc(w.workoutId),
        ])
        ..limit(1))
      .getSingleOrNull();

  JoinedSelectStatement<HasResultSet, dynamic> _workoutDetailsQuery(
    Expression<bool> filter,
  ) {
    final w = workouts;
    final we = workoutExercises;
    final e = exercises;
    final s = sets;
    return select(w).join([
      leftOuterJoin(we, we.workoutId.equalsExp(w.workoutId)),
      leftOuterJoin(e, e.exerciseId.equalsExp(we.exerciseId)),
      leftOuterJoin(s, s.workoutExerciseId.equalsExp(we.workoutExerciseId)),
    ])
      ..where(filter)
      ..orderBy([
        OrderingTerm.asc(w.createdAt),
        OrderingTerm.asc(w.workoutId),
        OrderingTerm.asc(we.order),
        OrderingTerm.asc(we.workoutExerciseId),
        OrderingTerm.asc(s.order),
        OrderingTerm.asc(s.setId)
      ]);
  }

  Future<List<TypedResult>> getWorkoutWithDetails(int workoutId) {
    return _workoutDetailsQuery(workouts.workoutId.equals(workoutId)).get();
  }

  Stream<List<TypedResult>> watchCurrentWorkoutWithDetails() {
    // Ограничиваем выбор ID до JOIN, иначе LIMIT обрежет подходы.
    final active = selectOnly(workouts)
      ..addColumns([workouts.workoutId])
      ..where(workouts.completedAt.isNull())
      ..orderBy([
        OrderingTerm.desc(workouts.createdAt),
        OrderingTerm.desc(workouts.workoutId),
      ])
      ..limit(1);
    return _workoutDetailsQuery(workouts.workoutId.isInQuery(active)).watch();
  }

  Stream<List<TypedResult>> watchCompletedWorkoutsWithDetails(
    DateTime start,
    DateTime end,
  ) {
    return _workoutDetailsQuery(
      workouts.completedAt.isNotNull() &
          workouts.createdAt.isBiggerOrEqualValue(start) &
          workouts.createdAt.isSmallerThanValue(end),
    ).watch();
  }

  /// Создать новую тренировку.
  Future<int> createWorkout({
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
      into(workouts).insert(
        WorkoutsCompanion(
          createdAt:
              createdAt != null ? Value(createdAt) : const Value.absent(),
          completedAt:
              completedAt != null ? Value(completedAt) : const Value.absent(),
        ),
      );

  /// Обновляем только даты, сохраняя объём и интенсивность в БД.
  Future<bool> updateWorkout(WorkoutData workout) async {
    final rowsAffected = await (update(workouts)
          ..where((w) => w.workoutId.equals(workout.workoutId)))
        .write(
      WorkoutsCompanion(
        createdAt: Value(workout.createdAt),
        completedAt: Value(workout.completedAt),
      ),
    );
    return rowsAffected > 0;
  }

  /// Удалить тренировку
  Future<int> deleteWorkout(int workoutId) =>
      (delete(workouts)..where((w) => w.workoutId.equals(workoutId))).go();

  /// Получить пагинированные тренировки пользователя
  Future<List<WorkoutData>> getWorkoutsPaginated({
    int offset = 0,
    int limit = 20,
  }) =>
      (select(workouts)
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)
            ])
            ..limit(limit, offset: offset))
          .get();

  /// Stream пагинированных тренировок пользователя
  Stream<List<WorkoutData>> watchWorkoutsPaginated({
    int offset = 0,
    int limit = 20,
  }) =>
      (select(workouts)
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)
            ])
            ..limit(limit, offset: offset))
          .watch();
}
