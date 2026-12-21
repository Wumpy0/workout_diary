part of '../app_database.dart';

extension ExerciseQueries on AppDatabase {
  /// Пока нет истории, показываем начало каталога вместо пустого списка.
  Stream<List<ExerciseData>> watchRecentExercises(
      {required int fallbackLimit}) {
    return customSelect(
      '''
      WITH recent AS (
        SELECT we.exercise_id, MAX(w.completed_at) AS last_used
        FROM workout_exercises we
        JOIN workouts w ON w.workout_id = we.workout_id
        WHERE w.completed_at IS NOT NULL
        GROUP BY we.exercise_id
      )
      SELECT e.* FROM exercises e
      LEFT JOIN recent r ON r.exercise_id = e.exercise_id
      WHERE r.exercise_id IS NOT NULL OR NOT EXISTS (SELECT 1 FROM recent)
      ORDER BY r.last_used DESC, e.normalized_name, e.exercise_id
      LIMIT CASE WHEN EXISTS (SELECT 1 FROM recent) THEN -1 ELSE ? END
      ''',
      variables: [Variable.withInt(fallbackLimit)],
      readsFrom: {exercises, workoutExercises, workouts},
    ).map((row) => exercises.map(row.data)).watch();
  }

  /// Получить все группы мышц
  Stream<List<String>> watchExerciseMuscleGroups() {
    final column = exercises.muscleGroup;
    final query = selectOnly(exercises, distinct: true)
      ..addColumns([column])
      ..orderBy([OrderingTerm.asc(column)]);
    return query.map((row) => row.read(column)!).watch();
  }

  /// Получить все типы упражнений
  Stream<List<String>> watchExerciseTypes() {
    final column = exercises.type;
    final query = selectOnly(exercises, distinct: true)
      ..addColumns([column])
      ..orderBy([OrderingTerm.asc(column)]);
    return query.map((row) => row.read(column)!).watch();
  }

  /// Получить упражнения по фильтру
  Stream<List<ExerciseData>> watchExercisesByCriteria({
    required String query,
    required int limit,
    int offset = 0,
    String? muscleGroup,
    String? type,
  }) {
    if (limit <= 0 || offset < 0) {
      throw ArgumentError('Некорректные границы страницы');
    }
    final normalizedName = exercises.normalizedName;
    final terms = _normalizeExerciseName(query)
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .toSet();
    final positions = [
      for (final term in terms)
        FunctionCallExpression<int>(
          'instr',
          [normalizedName, Variable.withString(term)],
        ),
    ];
    final statement = select(exercises);
    for (final position in positions) {
      statement.where((_) => position.isBiggerThanValue(0));
    }
    if (muscleGroup != null) {
      statement.where((e) => e.muscleGroup.equals(muscleGroup));
    }
    if (type != null) {
      statement.where((e) => e.type.equals(type));
    }
    statement.orderBy([
      if (positions.isNotEmpty)
        (_) => OrderingTerm.desc(positions.first.equals(1)),
      (_) => OrderingTerm.asc(normalizedName),
      (e) => OrderingTerm.asc(e.exerciseId),
    ]);
    statement.limit(limit, offset: offset);
    return statement.watch();
  }

  /// Получить упражнение по ID
  Future<ExerciseData?> getExerciseById(int exerciseId) =>
      (select(exercises)..where((e) => e.exerciseId.equals(exerciseId)))
          .getSingleOrNull();

  /// Получить упражнения по мышечной группе
  Future<List<ExerciseData>> getExercisesByMuscleGroup(String muscleGroup) =>
      (select(exercises)..where((e) => e.muscleGroup.equals(muscleGroup)))
          .get();

  /// Создать новое упражнение
  Future<int> createExercise({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  }) =>
      into(exercises).insert(
        ExercisesCompanion(
          name: Value(name),
          muscleGroup: Value(muscleGroup),
          type: Value(type),
          description: Value(description ?? ''),
        ),
      );

  /// Удалить упражнение
  Future<int> deleteExercise(int exerciseId) =>
      (delete(exercises)..where((e) => e.exerciseId.equals(exerciseId))).go();
}
