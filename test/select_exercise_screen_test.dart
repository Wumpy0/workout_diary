import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/exercises/domain/entities/exercise_entity.dart';
import 'package:workout_app/features/exercises/presentation/pages/select_exercise_screen.dart';
import 'package:workout_app/features/exercises/presentation/providers/exercise_presentation_providers.dart';

void main() {
  testWidgets('Ошибка группы не мешает выбрать тип и повторить загрузку',
      (tester) async {
    var attempts = 0;
    String? selectedType;
    String? selectedGroup;
    await tester.pumpWidget(ProviderScope(
        overrides: [
          exerciseMuscleGroupsProvider.overrideWith((ref) => ++attempts == 1
              ? Stream<List<String>>.error(Exception('Ошибка'))
              : Stream.value(['Спина'])),
          exerciseTypesProvider
              .overrideWith((ref) => Stream.value(['Базовое'])),
          exerciseSearchProvider.overrideWith((ref, request) {
            selectedType = request.criteria.type;
            selectedGroup = request.criteria.muscleGroup;
            return Stream.value((items: <ExerciseEntity>[], hasMore: false));
          }),
        ],
        child: MaterialApp(
            theme: AppTheme.light,
            home: SelectExerciseScreen(onSelect: (_) async => false))));
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byType(TextField), 'Тяга');
    await tester.pumpAndSettle();
    await tap('Тип упражнения');
    await tap('Базовое');
    expect(selectedType, 'Базовое');
    await tap('Повторить');
    await tap('Группа мышц');
    await tap('Спина');
    expect(selectedGroup, 'Спина');
    await tap('Спина');
    await tap('Все группы мышц');
    expect(selectedGroup, isNull);
    expect(selectedType, 'Базовое');
    await tap('Базовое');
    await tap('Все типы');
    expect(selectedType, isNull);
    expect(attempts, 2);
  });

  testWidgets(
      'Прокрутка подгружает страницу, повтор сохраняет список, поиск сбрасывает страницы',
      (tester) async {
    final requests = <(String, int)>[];
    int? selected;
    var fail = true;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        exerciseMuscleGroupsProvider
            .overrideWith((ref) => Stream.value(['Спина'])),
        exerciseTypesProvider.overrideWith((ref) => Stream.value(['Базовое'])),
        exerciseSearchProvider.overrideWith((ref, request) {
          final query = request.criteria.query;
          requests.add((query, request.page));
          if (request.page == 1 && fail) {
            fail = false;
            return Stream.error(Exception('Ошибка'));
          }
          final more = query.isEmpty && request.page == 0;
          return Stream.value((
            items: List.generate(more ? 20 : 1, (index) {
              final id = 1 + index + 20 * request.page;
              return ExerciseEntity(
                exerciseId: id,
                name: 'Упражнение $id',
                muscleGroup: 'Спина',
                type: 'Базовое',
                createdAt: DateTime(2026),
              );
            }),
            hasMore: more,
          ));
        }),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: SelectExerciseScreen(onSelect: (exercise) async {
          selected = exercise.exerciseId;
          return false;
        }),
      ),
    ));
    await tester.pumpAndSettle();
    expect(requests, [('', 0)]);
    final scroll =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(requests, [('', 0), ('', 1)]);
    expect(find.text('Упражнение 20'), findsOneWidget);
    final retry = find.text('Не удалось загрузить упражнения. Повторить');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    final last = find.text('Упражнение 21');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(selected, 21);
    expect(requests, [('', 0), ('', 1), ('', 1)]);
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Тяга');
    await tester.pumpAndSettle();
    expect(requests.where((request) => request.$1 == 'Тяга'), [('Тяга', 0)]);
    expect(find.text('Упражнение 1'), findsOneWidget);
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('Поиск и очистка на узком экране, ${theme.brightness}',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 550));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final items = [
        ExerciseEntity(
            exerciseId: 1,
            name: 'Жим гантелей',
            muscleGroup: 'Грудь',
            type: 'Базовое',
            createdAt: DateTime(2026))
      ];
      await tester.pumpWidget(ProviderScope(
          overrides: [
            exerciseMuscleGroupsProvider
                .overrideWith((ref) => Stream.value(['Грудь'])),
            exerciseTypesProvider
                .overrideWith((ref) => Stream.value(['Базовое'])),
            exerciseSearchProvider.overrideWith((ref, request) => Stream.value((
                  items: items
                      .where(
                          (item) => item.name.contains(request.criteria.query))
                      .toList(),
                  hasMore: false,
                ))),
          ],
          child: MaterialApp(
              theme: theme,
              home: SelectExerciseScreen(onSelect: (_) async => false))));
      await tester.pumpAndSettle();
      expect(find.text('Жим гантелей'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Тяга');
      await tester.pumpAndSettle();
      final input = tester.widget<InputDecorator>(find.byType(InputDecorator));
      expect(input.isFocused, isTrue);
      expect(input.decoration.focusedBorder, input.decoration.enabledBorder);
      expect(input.decoration.focusedBorder, isA<OutlineInputBorder>());
      expect(find.text('Упражнения не найдены'), findsOneWidget);
      await tester.tap(find.byTooltip('Очистить поиск'));
      await tester.pumpAndSettle();
      expect(find.text('Жим гантелей'), findsOneWidget);
    });
  }
}
