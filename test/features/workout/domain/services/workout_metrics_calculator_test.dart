import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/features/sets/domain/entities/set_entity.dart';
import 'package:workout_app/features/workout/domain/entities/workout_entity.dart';
import 'package:workout_app/features/workout/domain/entities/workout_exercise_entity.dart';

void main() {
  const first = SetEntity(setId: 1, workoutExerciseId: 1, weight: 10, reps: 12);

  test('Создание и изменение пересчитывают объём на каждом уровне', () {
    final sets = [first, first.copyWith(setId: 2, weight: 15, reps: 8)];
    final exercise = WorkoutExerciseEntity(
        workoutExerciseId: 1, workoutId: 42, exerciseId: 7, sets: sets);
    final items = [
      exercise,
      exercise.copyWith(workoutExerciseId: 2, sets: [first])
    ];
    final workout = WorkoutEntity(
        workoutId: 42, createdAt: DateTime(2026), workoutExercises: items);
    sets.clear();
    items.clear();
    expect(first.volume, 120);
    expect(exercise.volume, 240);
    expect(workout.volume, 360);
    expect(exercise.sets, hasLength(2));
    expect(workout.workoutExercises, hasLength(2));
    expect(() => exercise.sets!.clear(), throwsUnsupportedError);
    expect(() => workout.workoutExercises!.clear(), throwsUnsupportedError);
    final edited =
        exercise.copyWith(sets: [first.copyWith(weight: 20, reps: 8)]);
    expect(workout.copyWith(workoutExercises: [edited]).volume, 160);
    expect(workout.volume, 360);
    expect(edited.copyWith(sets: []).volume, 0);
    expect(workout.copyWith(workoutExercises: []).volume, 0);
  });

  test('Для новой тренировки достаточно даты, упражнения из каталога и подхода',
      () {
    const set = SetEntity(weight: 20, reps: 6);
    final entry = WorkoutExerciseEntity(exerciseId: 7, sets: [set]);
    final workout =
        WorkoutEntity(createdAt: DateTime(2026), workoutExercises: [entry]);
    expect(workout.workoutId, isNull);
    expect(entry.workoutId, isNull);
    expect(entry.workoutExerciseId, isNull);
    expect(set.workoutExerciseId, isNull);
    expect(set.setId, isNull);
    expect(workout.volume, 120);
  });

  test('Тренировка без упражнений создаётся с нулевым объёмом', () {
    final workout = WorkoutEntity(workoutId: 42, createdAt: DateTime(2026));
    expect(workout.volume, 0);
    expect(workout.workoutExercises, isEmpty);
  });

  test('Длительность считается в полных минутах с точностью дат SQLite', () {
    final start = DateTime.utc(2026, 1, 1, 10, 0, 0, 500);
    final active = WorkoutEntity(workoutId: 42, createdAt: start);
    expect(active.duration, 0);
    final end = DateTime.utc(2026, 1, 1, 10, 15);
    expect(active.copyWith(completedAt: end).duration, 15);
    final finished = WorkoutEntity(
        workoutId: 42,
        createdAt: start,
        completedAt: end.add(const Duration(seconds: 59)));
    expect(finished.duration, 15);
    expect(finished.copyWith(createdAt: end).duration, 0);
    expect(finished.copyWith(completedAt: DateTime.utc(2025)).duration, 0);
  });

  test('Длительность зависит только от дат тренировки', () {
    final workout = WorkoutEntity(
        workoutId: 42,
        createdAt: DateTime.utc(2026),
        completedAt: DateTime.utc(2026, 1, 1, 1));
    expect(workout.duration, 60);
    expect(workout.copyWith(notes: 'тест', workoutExercises: []).duration, 60);
    expect(
        workout.copyWith(createdAt: DateTime.utc(2026, 1, 1, 0, 10)).duration,
        50);
    expect(workout.copyWith(completedAt: DateTime.utc(2026, 1, 1, 2)).duration,
        120);
  });

  test('Замена списка пересчитывает объём, правка заметок сохраняет его', () {
    // Разные контрольные значения позволяют заметить случайный пересчёт.
    const stored = SetEntity(
        setId: 1,
        workoutExerciseId: 1,
        weight: 10,
        reps: 12,
        volume: 121,
        restTime: 60,
        notes: '');
    final exercise = WorkoutExerciseEntity(
        workoutExerciseId: 1,
        workoutId: 42,
        exerciseId: 7,
        sets: null,
        volume: 122);
    final workout = WorkoutEntity(
        workoutId: 42,
        createdAt: DateTime(2026),
        workoutExercises: null,
        volume: 123);
    expect(stored.copyWith(notes: 'тест').volume, 121);
    expect(stored.copyWith(weight: 15).volume, 180);
    expect(stored.copyWith(reps: 5).volume, 50);
    expect(exercise.copyWith(notes: 'тест').volume, 122);
    expect(workout.copyWith(notes: 'тест').volume, 123);
    expect(workout.copyWith(completedAt: DateTime(2027)).volume, 123);
    final loaded = exercise.copyWith(sets: [stored]);
    expect(loaded.volume, 121);
    expect(workout.copyWith(workoutExercises: [loaded]).volume, 121);
    expect(exercise.copyWith(sets: []).volume, 0);
    expect(workout.copyWith(workoutExercises: []).volume, 0);
    expect(exercise.copyWith(sets: [first]).volume, 120);
    expect(workout.workoutExercises, isNull);
    expect(exercise.sets, isNull);
  });
}
