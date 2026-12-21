import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  Directory? directory;
  final date = DateTime(2026, 1, 1);

  setUp(() {
    db = AppDatabase.inMemory();
  });
  tearDown(() async {
    await db.close();
    await directory?.delete(recursive: true);
    directory = null;
  });

  Future<int> workout({bool active = false, int day = 0}) {
    final start = date.add(Duration(days: day));
    return db.createWorkout(
        createdAt: start, completedAt: active ? null : start);
  }

  Future<int> add(int id, double weight,
      {int reps = 1, int exercise = 1}) async {
    final entry =
        await db.addExerciseToWorkout(workoutId: id, exerciseId: exercise);
    await db.addSet(workoutExerciseId: entry, weight: weight, reps: reps);
    return entry;
  }

  Future<WorkoutExerciseData> entry(int id) async {
    return (await db.getExercisesInWorkout(id)).single;
  }

  test(
      'Графики получают только последние завершённые тренировки и реагируют на правки',
      () async {
    await add(await workout(), 100);
    await add(await workout(), 0);
    final recent = await workout(day: 1);
    final item = await add(recent, 75, reps: 4);
    await workout(active: true, day: 2);
    final volume = StreamIterator(db.watchRecentWorkoutVolume(limit: 2));
    final intensity = StreamIterator(db.watchRecentWorkoutIntensity(limit: 2));
    addTearDown(volume.cancel);
    addTearDown(intensity.cancel);
    expect(await volume.moveNext(), isTrue);
    expect(await intensity.moveNext(), isTrue);
    expect(volume.current.map((row) => row.value), [0, 300]);
    expect(intensity.current.map((row) => row.value), [null, 75]);
    final set = (await db.getSetsForExercise(item)).single;
    await db.updateSet(set.copyWith(weight: 60));
    expect(await volume.moveNext(), isTrue);
    expect(await intensity.moveNext(), isTrue);
    expect(volume.current.last.value, 240);
    expect(intensity.current.last.value, 60);
    await db.deleteWorkout(recent);
    expect(await volume.moveNext(), isTrue);
    expect(await intensity.moveNext(), isTrue);
    expect(volume.current.map((row) => row.value), [100, 0]);
    expect(intensity.current.map((row) => row.value), [null, null]);
  });

  test('1ПМ считается для всех повторений, в график входят только 1–10',
      () async {
    final id = await workout();
    final item = await add(id, 100);
    for (final n in [2, 10, 11]) {
      await db.addSet(workoutExerciseId: item, weight: 100, reps: n);
    }
    await db.addSet(workoutExerciseId: item, weight: 0, reps: 6);
    final rows = await db.getSetsForExercise(item);
    expect(rows.map((s) => s.estimated1RM), [
      100,
      closeTo(106.6667, .001),
      closeTo(133.3333, .001),
      closeTo(136.6667, .001),
      0
    ]);
    expect(rows.every((s) => s.intensity == 0), isTrue);
    expect((await entry(id)).reference1RM, isNull);
    expect((await entry(id)).bestEstimated1RM, rows[2].estimated1RM);
    await db.deleteSet(rows[2].setId);
    expect((await entry(id)).bestEstimated1RM, rows[1].estimated1RM);
    await db.updateSet(rows[1].copyWith(reps: 11));
    expect((await entry(id)).bestEstimated1RM, 100);
    await db.deleteSet(rows.first.setId);
    expect((await entry(id)).bestEstimated1RM, isNull);
    expect(
        (await db.watchWorkoutStrengthInputs().first).single.bestEstimated1RM,
        isNull);
  });

  test(
      'Рекорд фиксируется со следующей тренировки, повторы объединяются по подходам',
      () async {
    final first = await workout();
    await add(first, 100);
    await add(first, 50, exercise: 2);
    final id = await workout();
    final a = await add(id, 120);
    await db.addSet(workoutExerciseId: a, weight: 60, reps: 12);
    await db.addSet(workoutExerciseId: a, weight: 0, reps: 6);
    await add(id, 60);
    await add(id, 25, exercise: 2);
    await add(id, 25, exercise: 3);
    final items = await db.getExercisesInWorkout(id);
    expect(items.map((e) => e.reference1RM), [100, 100, 50, null]);
    expect(
        (await db.getSetsForExercise(a)).map((s) => s.intensity), [120, 60, 0]);
    expect(items.map((e) => e.intensityAvg), [90, 60, 50, 0]);
    // Жим (120 + 60 + 60) / 3 = 80, второе упражнение 50.
    expect((await db.getWorkoutById(id))!.intensityAvg, 65);
    final inputs = await db.watchWorkoutStrengthInputs().first;
    expect(
        inputs
            .where((r) => r.workoutId == id && r.exerciseId == 1)
            .single
            .bestEstimated1RM,
        120);
    final next = await workout(active: true);
    await add(next, 60);
    expect((await entry(next)).reference1RM, 120);
    await db.removeExerciseFromWorkout(a);
    expect((await entry(next)).reference1RM, 100);
    expect((await db.getWorkoutById(id))!.intensityAvg, 55);
  });

  test('Пять выполнений исключают дубли, пропуски и незавершённые тренировки',
      () async {
    final record = await workout();
    final peak = await add(record, 200);
    final duplicate = await workout();
    await add(duplicate, 90);
    await add(duplicate, 100);
    await add(await workout(active: true), 900);
    for (var i = 0; i < 3; i++) {
      await add(await workout(), 80);
    }
    final gap = await workout();
    await add(gap, 60, reps: 12);
    final fifth = await workout();
    await add(fifth, 80);
    final sixth = await workout();
    await add(sixth, 70);
    expect((await entry(gap)).reference1RM, 200);
    expect((await entry(fifth)).reference1RM, 200);
    expect((await entry(sixth)).reference1RM, 100);
    final set = (await db.getSetsForExercise(peak)).single;
    await db.editWorkout(() async {
      await db.updateSet(set.copyWith(weight: 500));
      await db.updateSet(set.copyWith(weight: 150));
    });
    expect((await entry(gap)).reference1RM, 150);
    expect((await entry(gap)).intensityAvg, 40);
    expect((await entry(fifth)).reference1RM, 150);
    expect((await entry(sixth)).reference1RM, 100);
    await db.deleteWorkout(record);
    expect((await entry(gap)).reference1RM, 100);
    expect((await entry(fifth)).reference1RM, 100);
    expect(await db.getSetsForExercise(peak), isEmpty);
  });

  test(
      'Перенос даты, завершение и удаление меняют опору последующих тренировок',
      () async {
    final first = await workout(active: true);
    await add(first, 100);
    final second = await workout(day: 1);
    await add(second, 80);
    expect((await entry(second)).reference1RM, isNull);
    final row = (await db.getWorkoutById(first))!;
    await db.updateWorkout(row.copyWith(completedAt: Value(date)));
    expect((await entry(second)).reference1RM, 100);
    final later = date.add(const Duration(days: 3));
    await db.updateWorkout(
        row.copyWith(createdAt: later, completedAt: Value(later)));
    expect((await entry(first)).reference1RM, 80);
    expect((await entry(second)).reference1RM, isNull);
    await db.deleteWorkoutCascadeTransaction(second);
    expect((await entry(first)).reference1RM, isNull);
    expect((await db.getWorkoutById(first))!.intensityAvg, 0);
  });

  test('Откат пакетной правки не оставляет отложенных изменений', () async {
    final first = await workout();
    final peak = await add(first, 100);
    final second = await workout();
    await add(second, 60);
    final set = (await db.getSetsForExercise(peak)).single;
    await expectLater(db.editWorkout<void>(() async {
      await db.deleteSet(set.setId);
      throw StateError('Отмена');
    }), throwsStateError);
    expect((await entry(second)).reference1RM, 100);
    await db.updateSet(set.copyWith(weight: 120));
    expect((await entry(second)).intensityAvg, 50);
  });

  test('Добавление задним числом меняет только зависимое упражнение', () async {
    final prior = await workout();
    await add(prior, 100, exercise: 2);
    final current = await workout(day: 2, active: true);
    await add(current, 50);
    await add(current, 75, exercise: 2);
    expect((await db.getWorkoutById(current))!.intensityAvg, 75);
    final earlier = await workout(day: 1);
    await add(earlier, 100);
    final entries = await db.getExercisesInWorkout(current);
    expect(entries.map((e) => e.intensityAvg), [50, 75]);
    expect((await db.getWorkoutById(current))!.intensityAvg, 62.5);
    await db.deleteWorkout(earlier);
    expect((await db.getWorkoutById(current))!.intensityAvg, 75);
  });

  test('После повторного открытия файла пересчёт истории сохраняется',
      () async {
    final dir = await Directory.systemTemp.createTemp('workout_metrics_');
    final file = File('${dir.path}/metrics.db');
    directory = dir;
    await db.close();
    db = AppDatabase.file(file);
    final first = await workout();
    final peak = await add(first, 100);
    final second = await workout();
    await add(second, 60);
    await db.close();
    db = AppDatabase.file(file);
    await db.deleteSet((await db.getSetsForExercise(peak)).single.setId);
    expect((await entry(second)).reference1RM, isNull);
    expect((await db.getWorkoutById(second))!.intensityAvg, 0);
  });
}
