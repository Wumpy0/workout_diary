import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/features/home/domain/services/strength_index_calculator.dart';
import 'package:workout_app/features/home/domain/usecases/watch_strength_index_use_case.dart';
import 'package:workout_app/features/workout/data/repositories/workout_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('SQLite: завершение, изменение базы, удаление и одинаковые даты',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final exercise = await (db.select(db.exercises)..limit(1)).getSingle();
    final date = DateTime(2026, 1, 1);
    final empty = await db.createWorkout(createdAt: date, completedAt: date);
    final ids = <int>[];
    for (int i = 0; i < 4; i++) {
      final id = await db.createWorkout(
          createdAt: date, completedAt: i == 3 ? null : date);
      ids.add(id);
      final entry = await db.addExerciseToWorkout(
          workoutId: id, exerciseId: exercise.exerciseId);
      await db.addSet(
          workoutExerciseId: entry, weight: i == 3 ? 110 : 100, reps: 6);
    }
    final watch = WatchStrengthIndexUseCase(
        workoutRepository: WorkoutRepositoryImpl(database: db),
        calculator: StrengthIndexCalculator());
    final events = StreamIterator(watch().timeout(const Duration(seconds: 5)));
    addTearDown(events.cancel);
    await events.moveNext();
    expect(events.current.map((p) => p.workoutId), [empty, ...ids.take(3)]);
    expect(events.current.every((p) => !p.hasScore), isTrue);
    final current = (await db.getWorkoutById(ids.last))!;
    await db.updateWorkout(current.copyWith(completedAt: Value(date)));
    await events.moveNext();
    expect(events.current.last.index, closeTo(110, 1e-8));
    final first = (await db.select(db.sets).get()).first;
    await db.updateSet(first.copyWith(weight: 130));
    await events.moveNext();
    expect(events.current.last.index, closeTo(100, 1e-8));
    await db.deleteWorkoutCascadeTransaction(ids.first);
    await events.moveNext();
    expect(events.current.last.index, isNull);
  });
}
