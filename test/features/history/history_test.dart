import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/core/providers/database_providers.dart';
import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/history/data/repositories/history_repository_impl.dart';
import 'package:workout_app/features/history/domain/entities/workout_details.dart';
import 'package:workout_app/features/history/domain/usecases/history_exception.dart';
import 'package:workout_app/features/history/domain/usecases/save_workout_edits_use_case.dart';
import 'package:workout_app/features/history/domain/usecases/watch_day_workouts_use_case.dart';
import 'package:workout_app/features/history/presentation/pages/workout_history_screen.dart';
import 'package:workout_app/features/history/presentation/providers/workout_edit_controller.dart';
import 'package:workout_app/features/home/domain/services/strength_index_calculator.dart';
import 'package:workout_app/features/sets/domain/entities/set_entity.dart';
import 'package:workout_app/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:workout_app/features/workout/domain/entities/workout_entity.dart';
import 'package:workout_app/features/workout/domain/entities/workout_exercise_entity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('ru_RU'));
  late AppDatabase db;
  late HistoryRepositoryImpl repo;
  late WatchDayWorkoutsUseCase watchDay;
  late SaveWorkoutEditsUseCase save;
  late ExerciseData exercise;
  final day = DateTime(2026, 12, 31);
  final tomorrow = DateTime(2027);
  setUp(() async {
    db = AppDatabase.inMemory();
    final workouts = WorkoutRepositoryImpl(database: db);
    watchDay = WatchDayWorkoutsUseCase(repository: workouts);
    repo = HistoryRepositoryImpl(database: db, workoutRepository: workouts);
    save = SaveWorkoutEditsUseCase(repository: repo);
    exercise = await (db.select(db.exercises)..limit(1)).getSingle();
  });
  tearDown(() => db.close());

  Future<int> create(DateTime date, {bool active = false}) async {
    final id = await db.createWorkout(
        createdAt: date,
        completedAt: active ? null : date.add(const Duration(hours: 1)));
    final item = await db.addExerciseToWorkout(
        workoutId: id, exerciseId: exercise.exerciseId);
    await db.addSet(
        workoutExerciseId: item, weight: 20, reps: 5, notes: 'тест');
    return id;
  }

  test(
      'Граница года, одинаковые даты, активная тренировка и удаление только выбранной',
      () async {
    final first = await create(day);
    final second = await create(day);
    final active = await create(day, active: true);
    await create(tomorrow);
    expect(
        await repo.watchDays(day, DateTime(2027, 1, 7)).first, {day, tomorrow});
    final items = await watchDay(day).first;
    expect(items.map((e) => e.workoutId), [first, second]);
    await save(items.last, items.last.copyWith(workoutExercises: []));
    expect(await db.getWorkoutById(second), isNull);
    expect((await db.getCurrentWorkout())!.workoutId, active);
    expect((await watchDay(day).first).single.workoutId, first);
  });

  test(
      'Изменение базы индекса силы обновляет последующие точки и сохраняет даты и ID',
      () async {
    for (var i = 0; i < 4; i++) {
      await create(day.add(Duration(hours: i)));
    }
    final stream = StreamIterator(db
        .watchWorkoutStrengthInputs()
        .map(StrengthIndexCalculator().calculate));
    addTearDown(stream.cancel);
    await stream.moveNext();
    final before = stream.current.last.index;
    final original = (await watchDay(day).first).first;
    final item = original.entries.single;
    final updated = SetEntity(
        setId: item.loadedSets.single.setId,
        weight: 40,
        reps: 5,
        restTime: 90,
        notes: 'новая');
    await save(
        original,
        original.copyWith(workoutExercises: [
          item.copyWith(sets: [updated])
        ]));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.last.index, isNot(before));
    final last = await db.getWorkoutById(stream.current.last.workoutId);
    expect(last!.intensityAvg, closeTo(20 / (40 * (1 + 5 / 30)) * 100, 1e-8));
    final row = (await db.getWorkoutById(original.workoutId!))!;
    expect(row.volume, 200);
    expect(row.createdAt, original.createdAt);
    expect(row.completedAt, original.completedAt);
    expect(
        (await watchDay(day).first)
            .first
            .entries
            .single
            .loadedSets
            .single
            .matches(updated),
        isTrue);
    await expectLater(save(original, original.copyWith(workoutExercises: [])),
        throwsA(isA<HistoryException>()));
  });

  test('Откат при чужом подходе, повтор упражнения и нумерация после удаления',
      () async {
    await create(day);
    await create(day);
    final list = await watchDay(day).first;
    final a = list.first;
    final item = a.entries.single;
    const added = SetEntity(weight: 10, reps: 6, restTime: 60, notes: '');
    await expectLater(
        save(
            a,
            a.copyWith(workoutExercises: [
              item.copyWith(sets: [
                added,
                list.last.entries.single.loadedSets.single
                    .copyWith(workoutExerciseId: item.workoutExerciseId)
              ])
            ])),
        throwsA(isA<HistoryException>()));
    expect((await watchDay(day).first).first.matches(a), isTrue);
    await save(
        a,
        a.copyWith(workoutExercises: [
          item.copyWith(sets: [added]),
          WorkoutExerciseEntity(
              exerciseId: item.exerciseId,
              exercise: item.exercise,
              sets: [added])
        ]));
    final result = (await watchDay(day).first).first;
    expect(result.entries.length, 2);
    expect(
        (await db.getSetsForExercise(item.workoutExerciseId!)).single.order, 1);
    expect((await db.getWorkoutById(a.workoutId!))!.volume, 120);
  });

  test('Незагруженные данные нельзя принять за удаление', () async {
    final id = await create(day);
    final original = (await watchDay(day).first).single;
    final incomplete = WorkoutEntity(
      workoutId: id,
      createdAt: original.createdAt,
      completedAt: original.completedAt,
      workoutExercises: null,
    );
    await expectLater(
        save(original, incomplete), throwsA(isA<HistoryException>()));
    final entry = original.entries.single;
    final missingSets = WorkoutExerciseEntity(
      workoutExerciseId: entry.workoutExerciseId,
      exerciseId: entry.exerciseId,
      sets: null,
    );
    await expectLater(
        save(original, original.copyWith(workoutExercises: [missingSets])),
        throwsA(isA<HistoryException>()));
    expect((await db.getWorkoutById(id))!.volume, 100);
  });

  test('Два повтора без ID редактируются независимо до сохранения', () async {
    await create(day);
    final original = (await watchDay(day).first).single;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final provider = workoutEditProvider(original);
    final editor = container.read(provider.notifier);
    final exercise = original.entries.single.exercise!;
    const first = SetEntity(weight: 10, reps: 5);
    editor.addExercise(exercise, first);
    editor.addExercise(exercise, first);
    final entries = container.read(provider).entries;
    expect(entries.last.workoutExerciseId, isNull);
    final key = editor.keyFor(entries.last);
    expect(key, isNot(editor.keyFor(entries[1])));
    editor.changeSet(entries.last, null, first);
    final repeated = container.read(provider).entries.last;
    editor.changeSet(repeated, 1, first.copyWith(weight: 20));
    final changed = container.read(provider).entries.last;
    expect(changed.loadedSets.map((set) => set.weight), [10, 20]);
    editor.changeSet(changed, 0, null);
    final updated = container.read(provider);
    expect(editor.keyFor(updated.entries.last), key);
    expect(updated.volume, 250);
    expect(original.volume, 100);
    editor.changeSet(entries[1], 0, null);
    final edited = container.read(provider);
    expect(edited.volume, 200);
    await save(original, edited);
    final result = (await watchDay(day).first).single;
    expect(result.entries, hasLength(2));
    final added = result.entries.last;
    expect(added.workoutExerciseId, isNotNull);
    expect(added.loadedSets.single.setId, isNotNull);
    expect(added.loadedSets.single.workoutExerciseId, added.workoutExerciseId);
    expect(added.loadedSets.single.weight, 20);
  });

  testWidgets(
      'Добавление из каталога остаётся в черновике до сохранения за выбранный день',
      (t) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final prior = DateUtils.addDaysToDate(today, -7);
    final id = await create(prior);
    final active = await create(today, active: true);
    await t.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
            theme: AppTheme.dark, home: const WorkoutHistoryScreen())));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.byTooltip('Предыдущая неделя'));
    await tap(find.byTooltip('Редактировать тренировку 1'));
    await tap(find.byTooltip('Добавить упражнение'));
    await tap(find.byType(ListTile).first);
    await t.enterText(find.byType(TextFormField).first, '10');
    await tap(find.byType(FilledButton));
    expect((await db.getExercisesInWorkout(id)).length, 1);
    expect(find.byType(ListTile), findsNWidgets(2));
    await tap(find.byTooltip('Сохранить изменения'));
    expect((await db.getExercisesInWorkout(id)).length, 2);
    expect(find.byType(ListTile), findsNWidgets(2));
    expect((await db.getCurrentWorkout())!.workoutId, active);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });

  testWidgets(
      'Карандаш второй тренировки открывает только её, ошибка сохранения сохраняет черновик',
      (t) async {
    final date = DateTime.now();
    final first = await create(date);
    final second = await create(date);
    await t.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
            theme: AppTheme.light, home: const WorkoutHistoryScreen())));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.text(exercise.name), findsOneWidget);
    await tap(find.text('Тренировка 2'));
    expect(find.text(exercise.name), findsNWidgets(2));
    await tap(find.byTooltip('Редактировать тренировку 2'));
    await tap(find.text(exercise.name));
    await tap(find.text('Добавить подход'));
    await tap(find.byType(FilledButton));
    expect(find.byTooltip('Удалить подход 2'), findsOneWidget);
    await db.customStatement(
        "CREATE TRIGGER fail_save BEFORE INSERT ON sets BEGIN SELECT RAISE(ABORT, 'test'); END");
    await tap(find.byTooltip('Сохранить изменения'));
    expect(find.byTooltip('Удалить подход 2'), findsOneWidget);
    expect((await db.getWorkoutById(second))!.volume, 100);
    await db.customStatement('DROP TRIGGER fail_save');
    await tap(find.byTooltip('Сохранить изменения'));
    expect((await db.getWorkoutById(first))!.volume, 100);
    expect((await db.getWorkoutById(second))!.volume, 200);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });

  testWidgets(
      'Редактор отменяет изменения по возврату и удаляет пустую тренировку только по галочке',
      (t) async {
    final id = await create(DateTime.now());
    await t.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
            theme: AppTheme.dark, home: const WorkoutHistoryScreen())));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.byTooltip('Предыдущая неделя'));
    expect(find.text('В этот день тренировок нет'), findsOneWidget);
    await tap(find.text('Сегодня'));
    await tap(find.text(exercise.name));
    expect(find.byTooltip('Удалить подход 1'), findsNothing);
    await tap(find.byTooltip('Заметка к подходу 1'));
    expect(find.text('тест'), findsOneWidget);
    await tap(find.text('Закрыть'));
    expect(find.byType(AlertDialog), findsNothing);
    Future<void> edit() async {
      await tap(find.byTooltip('Редактировать тренировку 1'));
      await tap(find.text(exercise.name));
    }

    await edit();
    await tap(find.byTooltip('Удалить подход 1'));
    expect(await db.getWorkoutById(id), isNotNull);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(await db.getWorkoutById(id), isNotNull);
    await edit();
    await tap(find.byTooltip('Редактировать подход 1'));
    await t.enterText(find.byType(TextFormField).first, '30');
    await tap(find.byType(FilledButton));
    expect((await db.getWorkoutById(id))!.volume, 100);
    await tap(find.byTooltip('Сохранить изменения'));
    expect((await db.getWorkoutById(id))!.volume, 150);
    await edit();
    await tap(find.byTooltip('Удалить подход 1'));
    await tap(find.byTooltip('Удалить тренировку'));
    expect(await db.getWorkoutById(id), isNull);
    expect(find.text('В этот день тренировок нет'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });
}
