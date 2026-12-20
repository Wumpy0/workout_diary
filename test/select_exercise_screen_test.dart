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
          exerciseSearchProvider.overrideWith((ref, criteria) {
            selectedType = criteria.type;
            selectedGroup = criteria.muscleGroup;
            return Stream.value(<ExerciseEntity>[]);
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
            exerciseSearchProvider.overrideWith((ref, criteria) => Stream.value(
                items
                    .where((item) => item.name.contains(criteria.query))
                    .toList())),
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
