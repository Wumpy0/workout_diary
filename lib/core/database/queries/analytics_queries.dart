part of '../app_database.dart';

extension AnalyticsQueries on AppDatabase {
  /// Сохраняем в потоке и завершённые тренировки без подходов.
  Stream<
      List<
          ({
            int workoutId,
            DateTime createdAt,
            int? exerciseId,
            double? bestEstimated1RM
          })>> watchWorkoutStrengthInputs() {
    final best = workoutExercises.bestEstimated1RM.max();
    // Изменения подходов обновляют максимумы через триггеры SQLite.
    final query = selectOnly(workouts)
      ..addColumns([
        workouts.workoutId,
        workouts.createdAt,
        workoutExercises.exerciseId,
        best
      ])
      ..join([
        leftOuterJoin(workoutExercises,
            workoutExercises.workoutId.equalsExp(workouts.workoutId),
            useColumns: false),
      ])
      ..where(workouts.completedAt.isNotNull())
      ..groupBy(
          [workouts.workoutId, workouts.createdAt, workoutExercises.exerciseId])
      ..orderBy([
        OrderingTerm.asc(workouts.createdAt),
        OrderingTerm.asc(workouts.workoutId),
        OrderingTerm.asc(workoutExercises.exerciseId),
      ]);

    return query
        .map((row) => (
              workoutId: row.read(workouts.workoutId)!,
              createdAt: row.read(workouts.createdAt)!,
              exerciseId: row.read(workoutExercises.exerciseId),
              bestEstimated1RM: row.read(best),
            ))
        .watch();
  }

  Stream<List<({DateTime date, double? value})>> watchRecentWorkoutVolume(
      {required int limit}) {
    return _watchRecentMetric(workouts.volume, limit);
  }

  Stream<List<({DateTime date, double? value})>> watchRecentWorkoutIntensity(
      {required int limit}) {
    // Без опорного 1ПМ ноль в БД означает отсутствие оценки.
    final intensity = FunctionCallExpression<double>('NULLIF', [
      workouts.intensityAvg,
      const Constant(0),
    ]);
    return _watchRecentMetric(intensity, limit);
  }

  Stream<List<({DateTime date, double? value})>> _watchRecentMetric(
    Expression<double> metric,
    int limit,
  ) {
    final query = selectOnly(workouts)
      ..addColumns([workouts.createdAt, metric])
      ..where(workouts.completedAt.isNotNull())
      ..orderBy([
        OrderingTerm.desc(workouts.createdAt),
        OrderingTerm.desc(workouts.workoutId),
      ])
      ..limit(limit);
    return query
        .map((row) =>
            (date: row.read(workouts.createdAt)!, value: row.read(metric)))
        .watch()
        .map((rows) => rows.reversed.toList());
  }

  /// Получить статистику за период
  Future<Map<String, dynamic>> getStatisticsForPeriod({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await getWorkoutsByDateRange(
      startDate: startDate,
      endDate: endDate,
    );

    int totalDuration = 0;
    double totalVolume = 0;
    double totalIntensity = 0;
    int measured = 0;

    for (final workout in workouts) {
      final end = workout.completedAt;
      if (end != null && end.isAfter(workout.createdAt)) {
        totalDuration += end.difference(workout.createdAt).inMinutes;
      }
      totalVolume += workout.volume;
      if (workout.intensityAvg > 0) {
        totalIntensity += workout.intensityAvg;
        measured++;
      }
    }

    return {
      'total_workouts': workouts.length,
      'total_duration': totalDuration,
      'total_volume': totalVolume,
      'average_intensity': measured == 0 ? 0 : totalIntensity / measured,
    };
  }
}
