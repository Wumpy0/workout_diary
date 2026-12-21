import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/features/home/domain/entities/workout_activity_entity.dart';
import 'package:workout_app/features/home/domain/usecases/watch_workout_activity_use_case.dart';
import 'package:workout_app/features/workout/data/repositories/workout_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('12 недель с понедельника, повторные тренировки и будущие дни', () {
    final today = DateTime(2026, 12, 9);
    final activity = WorkoutActivityEntity.fromDates([
      today,
      DateTime(2026, 12, 9, 10),
      DateTime(2026, 12, 10),
    ], today);
    expect(activity.startDate, DateTime(2026, 9, 21));
    expect(activity.trainingDays, {today});
    expect(activity.streakWeeks, 1);
    expect(WorkoutActivityEntity.fromDates([], today).streakWeeks, 0);
  });

  test('Серия пересекает Новый год и сохраняется до конца текущей недели', () {
    final days = List.generate(25, (i) => DateTime(2025, 12, 29 - i * 7));
    expect(
        WorkoutActivityEntity.fromDates(days, DateTime(2026, 1, 11))
            .streakWeeks,
        25);
    expect(
        WorkoutActivityEntity.fromDates(days, DateTime(2026, 1, 12))
            .streakWeeks,
        0);
    final next = DateTime(2026, 1, 12);
    expect(
        WorkoutActivityEntity.fromDates([...days, next], next).streakWeeks, 1);
  });

  test('Календарь реагирует на завершение и удаление тренировки', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final id = await db.createWorkout(createdAt: yesterday);
    final watch = WatchWorkoutActivityUseCase(
        workoutRepository: WorkoutRepositoryImpl(database: db));
    final stream = StreamIterator(watch());
    addTearDown(stream.cancel);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.trainingDays, isEmpty);
    final workout = (await db.getWorkoutById(id))!;
    await db
        .updateWorkout(workout.copyWith(completedAt: Value(DateTime.now())));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.trainingDays, {yesterday});
    await db.deleteWorkout(id);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.trainingDays, isEmpty);
  });
}
