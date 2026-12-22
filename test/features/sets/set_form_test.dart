import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/core/navigation/pages/splash_screen.dart';
import 'package:workout_app/core/providers/database_providers.dart';
import 'package:workout_app/features/exercises/domain/entities/exercise_entity.dart';
import 'package:workout_app/features/sets/domain/entities/set_entity.dart';
import 'package:workout_app/features/sets/presentation/pages/set_form_screen.dart';
import 'package:workout_app/features/workout/presentation/widgets/expandable_exercise_widget.dart';

void main() {
  final exercise = ExerciseEntity(
      exerciseId: 1,
      name: 'Жим гантелей',
      description: 'Описание жима гантелей',
      muscleGroup: 'Грудь',
      type: '',
      createdAt: DateTime(2026));
  const first = SetEntity(
      setId: 1,
      workoutExerciseId: 1,
      weight: 12.25,
      reps: 8,
      restTime: 90,
      notes: 'тяжело');
  final fields = find.byType(TextFormField);
  final button = find.byType(FilledButton);
  SetFormData? result;
  Future<void> open(WidgetTester t,
      {List<SetEntity> sets = const [], SetEntity? initial}) async {
    result = null;
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                body: TextButton(
                    onPressed: () async {
                      result = await Navigator.push<SetFormData>(
                          context,
                          MaterialPageRoute(
                              builder: (_) => SetFormScreen(
                                  exercise: exercise,
                                  sets: sets,
                                  initialSet: initial)));
                    },
                    child: const Text('open'))))));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }

  testWidgets('Описание упражнения открывается над номером подхода', (t) async {
    await open(t);
    final info = find.byTooltip('Описание упражнения');
    expect(t.getCenter(info).dy,
        lessThan(t.getCenter(find.text('1-й подход')).dy));
    await t.tap(info);
    await t.pumpAndSettle();
    expect(find.text(exercise.description!), findsOneWidget);
    await t.tap(find.text('Закрыть'));
    await t.pumpAndSettle();
    expect(find.text('1-й подход'), findsOneWidget);
  });

  testWidgets('Проверка ввода и сохранение первого подхода', (t) async {
    await open(t);
    expect(find.text('1-й подход'), findsOneWidget);
    await t.enterText(fields.at(1), '0');
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.text('Целое число от 1'), findsOneWidget);
    await t.enterText(fields.at(1), '12');
    await t.enterText(fields.first, '12,25');
    await t.pump();
    await t.tap(find.text('12,75'));
    await t.pump();
    await t.enterText(fields.at(3), ' тест ');
    await t.tap(button);
    await t.pumpAndSettle();
    expect(result, (weight: 12.75, reps: 12, restTime: 60, notes: 'тест'));
  });
  testWidgets('История, прокрутка и подстановка без заметки', (t) async {
    await open(t, sets: [first]);
    expect(find.text('2-й подход'), findsOneWidget);
    await t.tap(find.text('Предыдущий подход'));
    await t.pumpAndSettle();
    expect(find.text('1-й подход'), findsOneWidget);
    await t.drag(fields.first, const Offset(0, -65));
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
    expect(result!.weight, greaterThan(12.25));
    expect(result!.notes, '');
    expect(result!.restTime, 90);
    expect(result!.reps, 8);
  });
  testWidgets('Редактирование первого подхода и отмена', (t) async {
    await open(t,
        sets: [first, first.copyWith(setId: 2, weight: 15)], initial: first);
    expect(find.text('Изменить подход'), findsOneWidget);
    expect(find.text('тяжело'), findsOneWidget);
    expect(find.text('Предыдущий подход'), findsNothing);
    await t.tap(find.text('Выполненные подходы'));
    await t.pumpAndSettle();
    expect(find.text('12,25 кг × 8 повт.'), findsOneWidget);
    expect(find.text('15 кг × 8 повт.'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets(
      'Тренировка: отмена, первый подход, редактирование и второй подход',
      (t) async {
    final db = AppDatabase.inMemory();
    await t.runAsync(() => db.select(db.workouts).get());

    await t.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: SplashScreen())));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('Тренировки'));
    expect(find.widgetWithText(AppBar, 'Упражнения'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    await t.enterText(find.byType(TextField), 'жим');
    await t.pumpAndSettle();
    expect(find.text('Недавние'), findsOneWidget);
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(find.text('Добавить тренировку'), findsOneWidget);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'жим');
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.byTooltip('Все упражнения'));
    expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    final backPosition = t.getCenter(find.byType(BackButton));
    await tap(find.byType(ListTile).first);
    expect(t.getCenter(find.byType(BackButton)), backPosition);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Поиск упражнений'), findsOneWidget);
    expect(await db.select(db.workouts).get(), isEmpty);
    await tap(find.byType(ListTile).first);
    await t.enterText(fields.first, '12.25');
    await tap(button);
    expect(find.byType(BackButton), findsNothing);
    expect(t.getSize(find.byTooltip('Завершить тренировку')),
        const Size.square(48));
    final original = await db.select(db.sets).getSingle();
    expect(original.volume, 122.5);
    await tap(find.byType(ExpandableExerciseWidget));
    await tap(find.byTooltip('Редактировать подход 1'));
    await t.enterText(fields.at(1), '8');
    await tap(button);
    final updated = await db.select(db.sets).getSingle();
    expect(updated.setId, original.setId);
    expect(updated.order, original.order);
    expect(updated.volume, 98);
    await tap(find.text('Добавить подход'));
    await tap(button);
    expect((await db.select(db.sets).get()).length, 2);
    expect((await db.select(db.workouts).getSingle()).volume, 196);
    await tap(find.byTooltip('Удалить подход 1'));
    expect((await db.select(db.sets).getSingle()).order, 1);
    await tap(find.byTooltip('Удалить подход 1'));
    expect(await db.select(db.workouts).get(), isEmpty);
    expect(find.text('Недавние'), findsOneWidget);
    await tap(find.byType(ListTile).first);
    await t.enterText(fields.first, '15');
    await tap(button);
    await tap(find.byTooltip('Завершить тренировку'));
    expect(find.text('Недавние'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
    expect((await db.select(db.workouts).getSingle()).completedAt, isNotNull);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
    await t.runAsync(db.close);
    await t.pumpAndSettle();
  });
}
