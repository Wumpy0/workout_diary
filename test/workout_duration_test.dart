import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/features/workout/data/repositories/workout_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Новая схема хранит заметки только у подходов и требует интенсивность',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    for (final table in ['workouts', 'workout_exercises']) {
      final columns = await db.customSelect('PRAGMA table_info($table)').get();
      final names = columns.map((row) => row.read<String>('name'));
      for (final name in ['notes', 'fatigue_avg', 'duration']) {
        expect(names, isNot(contains(name)));
      }
      final intensity = columns
          .singleWhere((row) => row.read<String>('name') == 'intensity_avg');
      expect(intensity.read<int>('notnull'), 1);
    }
    final id = await db.createWorkout();
    final exercise = await (db.select(db.exercises)..limit(1)).getSingle();
    final entry = await db.addExerciseToWorkout(
        workoutId: id, exerciseId: exercise.exerciseId);
    await db.addSet(
        workoutExerciseId: entry, weight: 20, reps: 5, notes: 'тест');
    expect((await db.getWorkoutById(id))!.intensityAvg, 0);
    expect((await db.getExercisesInWorkout(id)).single.intensityAvg, 0);
    expect((await db.getSetsForExercise(entry)).single.notes, 'тест');
  });

  test('Длительность рассчитывается по датам в сущности и статистике',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final createdAt = DateTime.utc(2026, 11, 29);
    final workoutId = await db.createWorkout(createdAt: createdAt);
    final workout = (await db.getWorkoutById(workoutId))!;
    final completedAt = workout.createdAt.add(const Duration(seconds: 255));
    await db.updateWorkout(workout.copyWith(completedAt: Value(completedAt)));

    final repository = WorkoutRepositoryImpl(database: db);
    final completed = (await repository.getWorkoutById(workoutId))!;
    final stats = await db.getStatisticsForPeriod(
        startDate: createdAt, endDate: completedAt);
    expect(stats['total_duration'], 4);
    expect(completed.duration, 4);
    expect(completed.completedAt, completedAt);
    expect(await db.getCurrentWorkout(), isNull);
  });
}
