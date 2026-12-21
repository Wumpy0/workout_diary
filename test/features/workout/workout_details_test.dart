import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:workout_app/features/workout/domain/usecases/get_workout_with_details_use_case.dart';
import 'package:workout_app/features/workout/domain/usecases/watch_active_workout_with_details_use_case.dart';
import 'package:workout_app/features/workout/domain/usecases/workout_exception.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late WorkoutRepositoryImpl repository;
  late GetWorkoutWithDetailsUseCase getDetails;
  final date = DateTime(2026, 5, 1);

  setUp(() {
    db = AppDatabase.inMemory();
    repository = WorkoutRepositoryImpl(database: db);
    getDetails = GetWorkoutWithDetailsUseCase(workoutRepository: repository);
  });
  tearDown(() => db.close());

  test('По ID различаются отсутствующая тренировка и пустая завершённая',
      () async {
    await expectLater(getDetails(0), throwsA(isA<WorkoutException>()));
    expect(await getDetails(1), isNull);
    final id = await db.createWorkout(createdAt: date, completedAt: date);
    expect((await getDetails(id))!.workoutExercises, isEmpty);
    expect(await repository.watchCurrentWorkoutWithDetails().first, isNull);
  });

  test(
      'При равной дате выбирается последняя тренировка со всеми подходами и повторами упражнения',
      () async {
    final exercise = await (db.select(db.exercises)..limit(1)).getSingle();
    final older = await db.createWorkout(createdAt: date);
    final id = await db.createWorkout(createdAt: date);
    final first = await db.addExerciseToWorkout(
        workoutId: id, exerciseId: exercise.exerciseId);
    final second = await db.addExerciseToWorkout(
        workoutId: id, exerciseId: exercise.exerciseId);
    await db.addSet(
        workoutExerciseId: first, weight: 10, reps: 6, notes: 'первый');
    await db.addSet(workoutExerciseId: first, weight: 20, reps: 5);
    final current = (await repository.watchCurrentWorkoutWithDetails().first)!;
    expect(current.workoutId, id);
    expect(current.volume, 160);
    final items = current.workoutExercises!;
    expect(items.map((entry) => entry.workoutExerciseId), [first, second]);
    expect(items.first.exercise!.name, exercise.name);
    expect(items.first.sets!.map((set) => set.weight), [10, 20]);
    expect(items.first.sets!.first.notes, 'первый');
    expect(items.last.sets, isEmpty);
    expect((await getDetails(older))!.workoutExercises, isEmpty);
    expect((await getDetails(id))!.workoutExercises!.first.setsCount, 2);
  });

  test(
      'Подписка видит создание, изменение подхода и завершение без перезагрузки',
      () async {
    final exercise = await (db.select(db.exercises)..limit(1)).getSingle();
    final watch =
        WatchActiveWorkoutWithDetailsUseCase(workoutRepository: repository);
    final stream = StreamIterator(watch());
    addTearDown(stream.cancel);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isNull);
    final setId = await repository.addExerciseWithFirstSet(
      workoutId: null,
      exerciseId: exercise.exerciseId,
      weight: 10,
      reps: 6,
      restTime: 60,
      notes: '',
    );
    expect(await stream.moveNext(), isTrue);
    final current = stream.current!;
    expect(current.volume, 60);
    await db.updateSetDetails(
        setId: setId, weight: 20, reps: 6, restTime: 60, notes: '');
    expect(await stream.moveNext(), isTrue);
    expect(stream.current!.volume, 120);
    final row = (await db.getWorkoutById(current.workoutId!))!;
    await db.updateWorkout(row.copyWith(completedAt: Value(row.createdAt)));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isNull);
  });
}
